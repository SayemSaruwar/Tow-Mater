/// Formats Bangladeshi Taka (`৳`) amounts and ranges with thousands separators.
String formatTaka(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromRight = digits.length - i;
    if (i > 0 && fromRight % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return '${isNegative ? '-' : ''}৳${buffer.toString()}';
}

/// Formats a Taka range as `৳5,200 – ৳7,300`.
String formatTakaRange(int min, int max) =>
    '${formatTaka(min)} – ${formatTaka(max)}';
