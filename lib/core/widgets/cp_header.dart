import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'cp_icon.dart';

/// Top screen header (`40x40` circular back button + centered title) from Figma (`1:3`).
class CpHeader extends StatelessWidget {
  const CpHeader({
    super.key,
    this.title,
    this.onBack,
    this.trailing,
  });

  final String? title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          if (onBack != null)
            Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('cp_header_back'),
                onTap: onBack,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: CpIcon(
                      CpIconName.arrowLeft,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 40, height: 40),
          const SizedBox(width: 8),
          Expanded(
            child: title != null && title!.isNotEmpty
                ? Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: AppTypography.titleLarge,
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 40,
            height: 40,
            child: trailing ?? const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Segmented step progress bar (`4px` height, `6px` gap, `r: 2`) from Figma (`ONB-04`, `ONB-05`, `IND`, `BUS`).
class CpStepProgressBar extends StatelessWidget {
  const CpStepProgressBar({
    super.key,
    required this.currentStep,
    this.totalSteps = 5,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < totalSteps; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 4,
              decoration: BoxDecoration(
                color: i < currentStep
                    ? AppColors.primaryOrange
                    : AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
