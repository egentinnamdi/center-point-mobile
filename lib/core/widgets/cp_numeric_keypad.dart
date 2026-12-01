import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'cp_icon.dart';

/// Custom numeric keypad (`4 rows x 56px`, `gap: 6`, `r: 14`) from Figma (`ONB-05`, `IND-04`, `APP-03`).
class CpNumericKeypad extends StatelessWidget {
  const CpNumericKeypad({
    super.key,
    required this.onDigitPressed,
    required this.onBackspacePressed,
    this.bottomLeftChild,
  });

  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspacePressed;
  final Widget? bottomLeftChild;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRow(['1', '2', '3']),
        const SizedBox(height: 6),
        _buildRow(['4', '5', '6']),
        const SizedBox(height: 6),
        _buildRow(['7', '8', '9']),
        const SizedBox(height: 6),
        SizedBox(
          height: 56,
          child: Row(
            children: [
              Expanded(
                child: bottomLeftChild ?? const SizedBox.expand(),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _DigitKey(
                  digit: '0',
                  onTap: () => onDigitPressed('0'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const Key('keypad_backspace'),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onBackspacePressed();
                    },
                    child: const Center(
                      child: CpIcon(
                        CpIconName.arrowLeft,
                        size: 22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(List<String> digits) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          for (int i = 0; i < digits.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _DigitKey(
                digit: digits[i],
                onTap: () => onDigitPressed(digits[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({
    required this.digit,
    required this.onTap,
  });

  final String digit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('keypad_digit_$digit'),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Center(
          child: Text(
            digit,
            style: AppTypography.keypadDigit,
          ),
        ),
      ),
    );
  }
}
