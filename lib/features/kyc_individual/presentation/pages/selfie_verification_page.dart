import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/individual_kyc_submission.dart';
import '../../domain/entities/selfie_capture_payload.dart';
import '../controllers/individual_kyc_controller.dart';

/// `IND-03 · Selfie face match` (`3:410`) with live front-camera oval viewfinder.
class SelfieVerificationPage extends StatefulWidget {
  const SelfieVerificationPage({super.key, required this.controller});

  final IndividualKycController controller;

  @override
  State<SelfieVerificationPage> createState() => _SelfieVerificationPageState();
}

class _SelfieVerificationPageState extends State<SelfieVerificationPage>
    with WidgetsBindingObserver {
  final ImagePicker _imagePicker = ImagePicker();

  CameraController? _cameraController;
  bool _initializingCamera = false;
  bool _capturingFrame = false;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.controller.useDeviceCamera) {
      _initFrontCamera();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.controller.useDeviceCamera) return;
    final current = _cameraController;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _disposeCamera();
    } else if (state == AppLifecycleState.resumed &&
        current == null &&
        !_initializingCamera) {
      _initFrontCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeCamera();
    super.dispose();
  }

  Future<void> _disposeCamera() async {
    final old = _cameraController;
    _cameraController = null;
    if (old != null) {
      try {
        await old.dispose();
      } catch (_) {}
    }
  }

  Future<void> _initFrontCamera() async {
    if (_initializingCamera) return;
    setState(() {
      _initializingCamera = true;
      _cameraError = null;
    });

    try {
      final cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() {
          _initializingCamera = false;
          _cameraError = 'No camera detected on this device.';
        });
        return;
      }

      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final nextController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await nextController.initialize();
      if (!mounted) {
        await nextController.dispose();
        return;
      }

      await _disposeCamera();
      setState(() {
        _cameraController = nextController;
        _initializingCamera = false;
        _cameraError = null;
      });
    } on CameraException catch (e) {
      if (!mounted) return;
      final friendly = switch (e.code) {
        'CameraAccessDenied' ||
        'CameraAccessDeniedWithoutPrompt' ||
        'CameraAccessRestricted' =>
          'Camera permission denied. Allow camera access in your phone settings and tap Retry camera.',
        _ => e.description ?? 'Could not start front camera (${e.code}).',
      };
      setState(() {
        _initializingCamera = false;
        _cameraError = friendly;
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _initializingCamera = false;
        _cameraError =
            'Camera plugin not loaded in this build. Stop the app and do a full rebuild (flutter run).';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializingCamera = false;
        _cameraError = 'Could not open front camera: $e';
      });
    }
  }

  String _detectMimeType(String filename, Uint8List bytes) {
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46) {
      return 'image/webp';
    }
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<void> _onTakeSelfie() async {
    if (_capturingFrame || widget.controller.isLoading) return;

    // Automated tests & stub mode (no physical camera attached)
    if (!widget.controller.useDeviceCamera) {
      final ok = await widget.controller.captureSelfie(
        payload: SelfieCapturePayload.sandboxFallback(),
      );
      if (!mounted || !ok) return;
      context.push(AppRoutes.indCreatePin);
      return;
    }

    // 1. Primary path: capture directly from the live front-camera oval preview!
    final cam = _cameraController;
    if (cam != null && cam.value.isInitialized && !cam.value.isTakingPicture) {
      setState(() => _capturingFrame = true);
      try {
        final photo = await cam.takePicture();
        final bytes = await photo.readAsBytes();
        if (!mounted) return;
        setState(() => _capturingFrame = false);

        if (bytes.isEmpty) {
          widget.controller.setErrorMessage(
            'Captured photo was empty. Please hold steady and try again.',
          );
          return;
        }

        final filename = photo.name.isEmpty ? 'selfie.jpg' : photo.name;
        final payload = SelfieCapturePayload(
          imageBytes: bytes,
          filename: filename,
          mimeType: _detectMimeType(filename, bytes),
        );

        final ok = await widget.controller.captureSelfie(payload: payload);
        if (!mounted || !ok) return;
        await _disposeCamera();
        if (!mounted) return;
        context.push(AppRoutes.indCreatePin);
        return;
      } catch (e) {
        if (!mounted) return;
        setState(() => _capturingFrame = false);
        widget.controller.setErrorMessage(
          'Could not capture selfie ($e). Try again or upload from gallery.',
        );
        return;
      }
    }

    // 2. Secondary path: if live viewfinder failed to init, invoke native camera sheet
    await _pickImageViaSystem(ImageSource.camera);
  }

  Future<void> _pickImageViaSystem(ImageSource source) async {
    if (_capturingFrame || widget.controller.isLoading) return;
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1080,
        maxHeight: 1440,
        imageQuality: 85,
      );
      if (!mounted) return;
      if (picked == null) {
        widget.controller.setErrorMessage(
          'Selfie capture cancelled. Tap Take selfie to try again.',
        );
        return;
      }
      final bytes = await picked.readAsBytes();
      final filename = picked.name.isEmpty ? 'selfie.jpg' : picked.name;
      final payload = SelfieCapturePayload(
        imageBytes: bytes,
        filename: filename,
        mimeType: _detectMimeType(filename, bytes),
      );

      final ok = await widget.controller.captureSelfie(payload: payload);
      if (!mounted || !ok) return;
      await _disposeCamera();
      if (!mounted) return;
      context.push(AppRoutes.indCreatePin);
    } on MissingPluginException {
      if (!mounted) return;
      widget.controller.setErrorMessage(
        'Camera plugin needs a fresh app build. Stop the running app and re-run flutter run.',
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      widget.controller.setErrorMessage(
        e.message ?? 'Camera permission or hardware error. Try uploading from gallery.',
      );
    } catch (e) {
      if (!mounted) return;
      widget.controller.setErrorMessage(
        'Could not read photo ($e). Please try again.',
      );
    }
  }

  Widget _buildOvalContent(IndividualKycController ctrl) {
    final previewBytes = ctrl.capturedSelfieBytes;
    final cam = _cameraController;

    // Show captured portrait while uploading/verifying
    if (previewBytes != null && previewBytes.length > 256 && ctrl.isLoading) {
      return Image.memory(
        previewBytes,
        width: 210,
        height: 274,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const CpIcon(
          CpIconName.user,
          size: 108,
          color: AppColors.textOnDarkSubtle,
        ),
      );
    }

    // Live front-camera feed right inside the orange oval!
    if (cam != null && cam.value.isInitialized) {
      final previewSize = cam.value.previewSize;
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            // Android sensor previewSize is landscape (width > height); swap for portrait box
            width: previewSize?.height ?? 210,
            height: previewSize?.width ?? 274,
            child: CameraPreview(cam),
          ),
        ),
      );
    }

    if (_initializingCamera) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primaryOrange,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Starting camera…',
            style: AppTypography.captionMedium.copyWith(
              color: AppColors.textOnDarkSubtle,
            ),
          ),
        ],
      );
    }

    if (previewBytes != null && previewBytes.length > 256) {
      return Image.memory(
        previewBytes,
        width: 210,
        height: 274,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const CpIcon(
          CpIconName.user,
          size: 108,
          color: AppColors.textOnDarkSubtle,
        ),
      );
    }

    return const CpIcon(
      CpIconName.user,
      size: 108,
      color: AppColors.textOnDarkSubtle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final ctrl = widget.controller;
              final idLabel =
                  ctrl.idType == IdentityIdType.nin ? 'NIN' : 'BVN';
              final busy = ctrl.isLoading || _capturingFrame;
              final activeError = ctrl.errorMessage ?? _cameraError;

              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(
                      title: 'Take a selfie',
                      onBack: () => context.pop(),
                    ),
                    const SizedBox(height: 16),
                    const CpStepProgressBar(currentStep: 5, totalSteps: 5),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              height: 340,
                              decoration: BoxDecoration(
                                color: AppColors.brandNavy,
                                borderRadius: BorderRadius.circular(28),
                              ),
                              alignment: Alignment.center,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 210,
                                    height: 274,
                                    decoration: BoxDecoration(
                                      color: AppColors.navyCard,
                                      borderRadius: const BorderRadius.all(
                                        Radius.elliptical(105, 137),
                                      ),
                                      border: Border.all(
                                        color: AppColors.primaryOrange,
                                        width: 4,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    alignment: Alignment.center,
                                    child: ClipOval(
                                      child: SizedBox(
                                        width: 202,
                                        height: 266,
                                        child: _buildOvalContent(ctrl),
                                      ),
                                    ),
                                  ),
                                  if (_cameraError != null &&
                                      ctrl.useDeviceCamera)
                                    Positioned(
                                      bottom: 14,
                                      child: GestureDetector(
                                        onTap: _initFrontCamera,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryOrange,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            'Retry camera',
                                            style: AppTypography.captionMedium
                                                .copyWith(
                                                  color: AppColors.surface,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'We’ll compare your selfie with your $idLabel photo.',
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const _SelfieTipRow('Find good, even lighting'),
                            const SizedBox(height: 10),
                            const _SelfieTipRow(
                              'Remove glasses, cap or face mask',
                            ),
                            const SizedBox(height: 10),
                            const _SelfieTipRow(
                              'Keep your face inside the oval',
                            ),
                            if (activeError != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  activeError,
                                  style: AppTypography.captionMedium.copyWith(
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: ctrl.isLoading
                          ? 'Verifying face…'
                          : (_capturingFrame ? 'Capturing…' : 'Take selfie'),
                      isLoading: busy,
                      onPressed: busy ? null : _onTakeSelfie,
                    ),
                    if (ctrl.useDeviceCamera) ...[
                      const SizedBox(height: 4),
                      Center(
                        child: TextButton(
                          onPressed: busy
                              ? null
                              : () => _pickImageViaSystem(ImageSource.gallery),
                          child: Text(
                            'Upload from gallery instead',
                            style: AppTypography.captionMedium.copyWith(
                              color: AppColors.primaryOrange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SelfieTipRow extends StatelessWidget {
  const _SelfieTipRow(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: AppColors.successBg,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const CpIcon(
            CpIconName.check,
            size: 14,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppTypography.bodyMedium)),
      ],
    );
  }
}
