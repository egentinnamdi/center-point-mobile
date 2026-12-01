import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_text_field.dart';
import '../../domain/entities/individual_kyc_submission.dart';
import '../controllers/individual_kyc_controller.dart';

/// `IND-02 · BVN / NIN` (`3:358`).
class BvnNinPage extends StatefulWidget {
  const BvnNinPage({super.key, required this.controller});

  final IndividualKycController controller;

  @override
  State<BvnNinPage> createState() => _BvnNinPageState();
}

class _BvnNinPageState extends State<BvnNinPage> {
  late final TextEditingController _idController;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.controller.idNumber);
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();
    final ok = await widget.controller.submitIdentityNumber();
    if (!mounted || !ok) return;
    context.push(AppRoutes.indSelfieVerification);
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
              final isNin = ctrl.idType == IdentityIdType.nin;
              final idLabel = isNin ? 'NIN' : 'BVN';
              final ussdHint = isNin
                  ? 'Dial *346# to get your NIN.'
                  : 'Dial *565*0# to get your BVN.';

              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CpHeader(
                      title: 'Verify identity',
                      onBack: () => context.pop(),
                    ),
                    const SizedBox(height: 16),
                    const CpStepProgressBar(currentStep: 4, totalSteps: 5),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Verify your identity',
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Choose BVN or NIN. We’ll match it with a quick selfie.',
                              style: AppTypography.bodyLarge,
                            ),
                            const SizedBox(height: 18),
                            Container(
                              height: 48,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.borderSubtle,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _SegmentOption(
                                      key: const Key('id_toggle_bvn'),
                                      label: 'BVN',
                                      selected: !isNin,
                                      onTap: () => ctrl
                                          .selectIdType(IdentityIdType.bvn),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: _SegmentOption(
                                      key: const Key('id_toggle_nin'),
                                      label: 'NIN',
                                      selected: isNin,
                                      onTap: () => ctrl
                                          .selectIdType(IdentityIdType.nin),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            CpTextField(
                              key: const Key('ind_id_number'),
                              label: '$idLabel (11 digits)',
                              hintText: '1234 5678 901',
                              keyboardType: TextInputType.number,
                              controller: _idController,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(11),
                                const _ElevenDigitFormatter(),
                              ],
                              onChanged: ctrl.updateIdNumber,
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F3FE),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.infoBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: const CpIcon(
                                      CpIconName.shield,
                                      size: 18,
                                      color: AppColors.info,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Why we need this',
                                          style: AppTypography.labelMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'CBN rules require us to confirm your identity. We never share your $idLabel. $ussdHint',
                                          style: AppTypography.captionMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (ctrl.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                ctrl.errorMessage!,
                                style: AppTypography.captionMedium.copyWith(
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: 'Continue',
                      isLoading: ctrl.isLoading,
                      onPressed: _onContinue,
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

class _SegmentOption extends StatelessWidget {
  const _SegmentOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: selected ? AppColors.brandNavy : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ElevenDigitFormatter extends TextInputFormatter {
  const _ElevenDigitFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final capped = digits.length > 11 ? digits.substring(0, 11) : digits;
    final buf = StringBuffer();
    for (int i = 0; i < capped.length; i++) {
      if (i == 4 || i == 8) buf.write(' ');
      buf.write(capped[i]);
    }
    final formatted = buf.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
