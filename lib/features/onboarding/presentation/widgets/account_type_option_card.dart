import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_icon.dart';

/// Selectable account tier card (`3:110` / `3:131`) used on `ONB-03`.
class AccountTypeOptionCard extends StatelessWidget {
  const AccountTypeOptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.bullets,
    required this.isSelected,
    required this.onTap,
  });

  final CpIconName icon;
  final String title;
  final String subtitle;
  final List<String> bullets;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.warmSurfaceTint : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryOrange : AppColors.border,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryOrange
                        : AppColors.canvas,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: CpIcon(
                    icon,
                    size: 24,
                    color: isSelected
                        ? AppColors.surface
                        : AppColors.brandNavy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.titleLarge),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppTypography.captionMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryOrange
                        : AppColors.surface,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? null
                        : Border.all(color: AppColors.border, width: 2.0),
                  ),
                  alignment: Alignment.center,
                  child: isSelected
                      ? const CpIcon(
                          CpIconName.check,
                          size: 14,
                          color: AppColors.surface,
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            const SizedBox(height: 14),
            for (int i = 0; i < bullets.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Row(
                children: [
                  const CpIcon(
                    CpIconName.check,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(bullets[i], style: AppTypography.bodyMedium),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
