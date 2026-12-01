import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Semantic status variants from Figma Design System (`1:2` / `2:243`).
enum CpBadgeStatus {
  success('Successful', AppColors.successBg, AppColors.success),
  pending('Pending', AppColors.warningBg, AppColors.warning),
  failed('Failed', AppColors.dangerBg, AppColors.danger),
  info('In review', AppColors.infoBg, AppColors.info),
  pnd('PND · Restricted', AppColors.warningBg, AppColors.warning);

  const CpBadgeStatus(
    this.defaultLabel,
    this.backgroundColor,
    this.foregroundColor,
  );

  final String defaultLabel;
  final Color backgroundColor;
  final Color foregroundColor;
}

/// Pill badge (`r: 999`, `6x6` indicator dot + `12px` Medium text) from Figma (`1:2`).
class CpStatusPill extends StatelessWidget {
  const CpStatusPill({
    super.key,
    required this.status,
    this.label,
    this.showDot = true,
  });

  final CpBadgeStatus status;
  final String? label;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: status.foregroundColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label ?? status.defaultLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.captionMedium.copyWith(
                color: status.foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
