import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'cp_icon.dart';

/// Amber Post-No-Debit alert card (`2:248`) from Figma (`1:2`).
class CpPndBanner extends StatelessWidget {
  const CpPndBanner({
    super.key,
    this.title = 'Account under review (PND)',
    this.body =
        'You can receive money. Withdrawals and transfers unlock after approval — usually within 24 hours.',
    this.onTap,
  });

  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.warningBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.warningAccent, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.warningAccent,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const CpIcon(
                CpIconName.lock,
                size: 18,
                color: AppColors.surface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.labelMedium),
                  const SizedBox(height: 2),
                  Text(body, style: AppTypography.captionMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
