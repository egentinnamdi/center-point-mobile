import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Button variants from Figma Design System (`1:2` / `2:227`).
enum CpButtonVariant {
  primary,
  dark,
  secondary,
  ghost,
}

/// Exact `56px` Center Point button (`r: 14`) from Figma (`1:2`).
class CpButton extends StatelessWidget {
  const CpButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CpButtonVariant.primary,
    this.isLoading = false,
    this.leading,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final CpButtonVariant variant;
  final bool isLoading;
  final Widget? leading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    final (Color bg, Color fg, BorderSide? side) = switch (variant) {
      CpButtonVariant.primary => (
          AppColors.primaryOrange,
          AppColors.surface,
          null,
        ),
      CpButtonVariant.dark => (
          AppColors.brandNavy,
          AppColors.surface,
          null,
        ),
      CpButtonVariant.secondary => (
          AppColors.surface,
          AppColors.brandNavy,
          const BorderSide(color: AppColors.border, width: 1.5),
        ),
      CpButtonVariant.ghost => (
          Colors.transparent,
          AppColors.brandNavy,
          null,
        ),
    };

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: isEnabled || isLoading ? 1.0 : 0.5,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: side ?? BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isEnabled ? onPressed : null,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(fg),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (leading != null) ...[
                            leading!,
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  AppTypography.buttonLabel.copyWith(color: fg),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
