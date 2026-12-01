import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Single `56px`-tall OTP digit slot (`3:197`) used on `ONB-05`.
class OtpDigitBox extends StatelessWidget {
  const OtpDigitBox({
    super.key,
    required this.digit,
    required this.isActive,
  });

  final String digit;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? AppColors.primaryOrange : AppColors.border,
          width: isActive ? 2.0 : 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        digit,
        style: AppTypography.keypadDigit,
      ),
    );
  }
}
