import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Standard labeled input field (`52px` field height, `r: 12`) from Figma (`1:2` / `2:244`).
class CpTextField extends StatelessWidget {
  const CpTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.prefix,
    this.suffix,
    this.readOnly = false,
    this.autofocus = false,
    this.onTap,
  });

  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;
  final Widget? suffix;
  final bool readOnly;
  final bool autofocus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final field = SizedBox(
      height: 52,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        readOnly: readOnly,
        autofocus: autofocus,
        onTap: onTap,
        style: AppTypography.inputValue,
        cursorColor: AppColors.primaryOrange,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: prefix,
          suffixIcon: suffix,
        ),
      ),
    );

    if (label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label!, style: AppTypography.labelMedium),
        const SizedBox(height: 8),
        field,
      ],
    );
  }
}
