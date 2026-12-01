/// Shared pure-Dart Nigerian Naira formatting utilities across all features.
abstract final class CurrencyFormatter {
  static String wholeNaira(int naira) {
    final abs = naira.abs();
    final digits = abs.toString();
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return '${naira < 0 ? '-' : ''}₦$buf';
  }

  static String kobo(int kobo, {bool showSign = false}) {
    final abs = kobo.abs();
    final naira = abs ~/ 100;
    final remKobo = (abs % 100).toString().padLeft(2, '0');
    final whole = wholeNaira(naira);
    final sign = kobo < 0 ? '-' : (showSign && kobo > 0 ? '+' : '');
    return '$sign$whole.$remKobo';
  }
}
