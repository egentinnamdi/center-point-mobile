import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../controllers/pnd_compliance_controller.dart';

/// `PND-04 · Action needed` (`5:710`).
class PndActionNeededPage extends StatelessWidget {
  const PndActionNeededPage({super.key, required this.controller});

  final PndComplianceController controller;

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
              final data = controller.snapshot;
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                CpHeader(onBack: () => context.pop()),
                const SizedBox(height: 18),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.dangerBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: const CpIcon(
                            CpIconName.alert,
                            size: 30,
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'We need one more thing',
                          style: AppTypography.headingLarge,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Your account stays on PND until this is fixed.',
                          style: AppTypography.bodyLarge,
                        ),
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFF6C5C6),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'REASON',
                                style: AppTypography.captionMedium.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.danger,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                data.actionReason,
                                style: AppTypography.inputValue.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.border,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                data.actionTip,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        CpStatusPill(
                          status: CpBadgeStatus.failed,
                          label: data.actionBadgeLabel,
                        ),
                      ],
                    ),
                  ),
                ),
                CpButton(
                  label: 'Retake selfie',
                  onPressed: () =>
                      context.push(AppRoutes.indSelfieVerification),
                ),
                const SizedBox(height: 12),
                CpButton(
                  label: 'Contact support',
                  variant: CpButtonVariant.ghost,
                  onPressed: () => context.push(AppRoutes.supportChat),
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
