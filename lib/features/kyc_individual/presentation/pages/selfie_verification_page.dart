import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../domain/entities/individual_kyc_submission.dart';
import '../controllers/individual_kyc_controller.dart';

/// `IND-03 · Selfie face match` (`3:410`).
class SelfieVerificationPage extends StatelessWidget {
  const SelfieVerificationPage({super.key, required this.controller});

  final IndividualKycController controller;

  Future<void> _onTakeSelfie(BuildContext context) async {
    final ok = await controller.captureSelfie();
    if (!context.mounted || !ok) return;
    context.push(AppRoutes.indCreatePin);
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
              final idLabel =
                  controller.idType == IdentityIdType.nin ? 'NIN' : 'BVN';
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
                              child: Container(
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
                                alignment: Alignment.center,
                                child: const CpIcon(
                                  CpIconName.user,
                                  size: 108,
                                  color: AppColors.textOnDarkSubtle,
                                ),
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
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    CpButton(
                      label: 'Take selfie',
                      isLoading: controller.isLoading,
                      onPressed: () => _onTakeSelfie(context),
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
