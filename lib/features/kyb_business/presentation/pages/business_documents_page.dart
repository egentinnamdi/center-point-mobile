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
import '../../../../core/widgets/cp_status_pill.dart';
import '../../domain/entities/business_kyb_models.dart';
import '../controllers/business_kyb_controller.dart';

/// `BUS-04 · Upload documents` (`4:432`).
class BusinessDocumentsPage extends StatelessWidget {
  const BusinessDocumentsPage({super.key, required this.controller});

  final BusinessKybController controller;

  Future<void> _pickAndUpload(BuildContext context, BusinessDocumentItem doc) async {
    if (!controller.useDevicePicker) {
      await controller.uploadDocument(doc.id);
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Upload ${doc.title}', style: AppTypography.titleLarge),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CpIcon(
                    CpIconName.camera,
                    size: 22,
                    color: AppColors.brandNavy,
                  ),
                  title: const Text('Take photo of document'),
                  onTap: () => Navigator.of(sheetCtx).pop(ImageSource.camera),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CpIcon(
                    CpIconName.file,
                    size: 22,
                    color: AppColors.brandNavy,
                  ),
                  title: const Text('Choose from gallery'),
                  onTap: () => Navigator.of(sheetCtx).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1800,
      imageQuality: 85,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final lowerName = picked.name.toLowerCase();
    final mime = lowerName.endsWith('.png')
        ? 'image/png'
        : lowerName.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg';

    await controller.uploadDocument(
      doc.id,
      fileBytes: bytes,
      fileName: picked.name,
      mimeType: mime,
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
            listenable: controller,
            builder: (context, _) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(
                      title: 'Documents',
                      onBack: () => context.pop(),
                    ),
                    const SizedBox(height: 12),
                    const CpStepProgressBar(currentStep: 4, totalSteps: 4),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Upload business documents',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'PDF, JPG or PNG · max 10 MB each.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 16),
                            for (final doc in controller.documents) ...[
                              _DocumentCard(
                                document: doc,
                                onUploadTap: () => _pickAndUpload(context, doc),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (controller.errorMessage != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                controller.errorMessage!,
                                style: AppTypography.captionMedium.copyWith(
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: 'Continue',
                      onPressed: () => context.push(AppRoutes.busReviewSubmit),
                    ),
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

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.document,
    required this.onUploadTap,
  });

  final BusinessDocumentItem document;
  final VoidCallback onUploadTap;

  @override
  Widget build(BuildContext context) {
    final isUploaded = document.status == DocumentUploadStatus.uploaded;
    final isUploading = document.status == DocumentUploadStatus.uploading;

    return GestureDetector(
      onTap: isUploaded ? null : onUploadTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isUploaded ? AppColors.successBg : AppColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: CpIcon(
                    CpIconName.file,
                    size: 20,
                    color: isUploaded
                        ? AppColors.success
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        document.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.captionMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (isUploaded)
                  const CpStatusPill(
                    status: CpBadgeStatus.success,
                    label: 'Uploaded',
                  )
                else if (isUploading)
                  Text(
                    '${document.uploadProgress}%',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.primaryOrange,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandNavy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CpIcon(
                          CpIconName.arrowUp,
                          size: 14,
                          color: AppColors.surface,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Upload',
                          style: AppTypography.captionMedium.copyWith(
                            color: AppColors.surface,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (isUploading) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  value: document.uploadProgress / 100,
                  backgroundColor: AppColors.borderSubtle,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primaryOrange,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
