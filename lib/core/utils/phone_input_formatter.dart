import 'package:flutter/services.dart';

/// Formats raw Nigerian mobile digits (`8034567890`, `08034567890`, `+2348034567890`)
/// into `803 456 7890` grouping without truncating pasted `+234` prefixes.
class NigerianPhoneInputFormatter extends TextInputFormatter {
  const NigerianPhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    if (digits.startsWith('234') && digits.length >= 13) {
      digits = digits.substring(3);
    }
    if (digits.startsWith('0') && digits.length >= 11) {
      digits = digits.substring(1);
    }
    if (digits.length > 10) {
      digits = digits.substring(0, 10);
    }

    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 3 || i == 6) buffer.write(' ');
      buffer.write(digits[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
