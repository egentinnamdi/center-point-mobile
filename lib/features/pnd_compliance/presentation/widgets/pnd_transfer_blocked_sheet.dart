import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_button.dart';
import '../../../../core/widgets/cp_icon.dart';

/// Displays `PND-02 · Transfer blocked` (`5:531`) modal bottom sheet whenever
/// a user on Post-No-Debit taps a restricted outbound action.
Future<void> showPndTransferBlockedSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    barrierColor: AppColors.textPrimary.withValues(alpha: 0.55),
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: const CpIcon(
                  CpIconName.lock,
                  size: 30,
                  color: AppColors.warningAccent,
                ),
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Transfers unlock after approval',
                  style: AppTypography.headingLarge,
                ),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Your account is on Post-No-Debit while we finish checking your details. You can still receive money.',
                  style: AppTypography.bodyLarge,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: const [
                    _SheetStatusRow(
                      iconBg: AppColors.successBg,
                      icon: CpIconName.check,
                      iconColor: AppColors.success,
                      title: 'Identity (NIN + selfie)',
                      subtitle: 'Verified',
                    ),
                    _SheetStatusRow(
                      iconBg: AppColors.infoBg,
                      icon: CpIconName.more,
                      iconColor: AppColors.info,
                      title: 'Compliance review',
                      subtitle: 'In progress · usually within 24 hrs',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              CpButton(
                label: 'Check verification status',
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  context.push(AppRoutes.pndVerificationStatus);
                },
              ),
              const SizedBox(height: 12),
              CpButton(
                label: 'Okay, got it',
                variant: CpButtonVariant.ghost,
                onPressed: () => Navigator.of(sheetCtx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetStatusRow extends StatelessWidget {
  const _SheetStatusRow({
    required this.iconBg,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final Color iconBg;
  final CpIconName icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: CpIcon(icon, size: 14, color: iconColor),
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
        ],
      ),
    );
  }
}
