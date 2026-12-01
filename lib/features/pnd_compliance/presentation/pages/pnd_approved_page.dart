import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_icon.dart';

/// `PND-05 · Approved — full access` (`5:769`).
class PndApprovedPage extends StatelessWidget {
  const PndApprovedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: const BoxDecoration(
                              color: AppColors.successBg,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const CpIcon(
                                CpIconName.shield,
                                size: 32,
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'You’re fully verified!',
                          style: AppTypography.headingLarge,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Post-No-Debit has been lifted. Send money, pay bills and buy airtime freely.',
                          style: AppTypography.bodyLarge,
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'YOUR NEW LIMITS',
                                style: AppTypography.captionMedium.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const _LimitRow(
                                icon: CpIconName.transfer,
                                title: 'Daily transfers',
                                subtitle: 'Tier 2 · upgrade anytime',
                                trailing: '₦200,000',
                              ),
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.border,
                              ),
                              const _LimitRow(
                                icon: CpIconName.arrowDown,
                                title: 'Single deposit',
                                subtitle: 'No limit on receiving',
                                trailing: '₦500,000',
                              ),
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.border,
                              ),
                              const _LimitRow(
                                icon: CpIconName.receipt,
                                title: 'Bills & airtime',
                                subtitle: 'All networks & billers',
                                trailing: 'Unlocked',
                                trailingColor: AppColors.success,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                CpButton(
                  label: 'Start sending money',
                  onPressed: () => context.go(AppRoutes.appHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LimitRow extends StatelessWidget {
  const _LimitRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.trailingColor = AppColors.textPrimary,
  });

  final CpIconName icon;
  final String title;
  final String subtitle;
  final String trailing;
  final Color trailingColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: CpIcon(icon, size: 20, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.labelMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.captionMedium),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            style: AppTypography.labelMedium.copyWith(color: trailingColor),
          ),
        ],
      ),
    );
  }
}
