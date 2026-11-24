String _group(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return value < 0 ? '-$buffer' : buffer.toString();
}

/// 285120000 -> "285.120.000"
String formatVnd(num value) => _group(value.round());

/// +2.000 / -2.000 / 0 cho biến động giá theo kiểu chứng khoán.
String formatSignedVnd(num delta) {
  final rounded = delta.round();
  if (rounded == 0) return '0';
  return '${rounded > 0 ? '+' : '-'}${formatVnd(rounded.abs())}';
}

/// Same as [formatVnd] with the đồng suffix.
String formatDong(num value) => '${formatVnd(value)} đ';

/// 12480 -> "12.480", 12480.5 -> "12.480,5"
String formatKg(double value) {
  if ((value - value.roundToDouble()).abs() < 0.05) {
    return _group(value.round());
  }
  return formatVnd(value.floor()).replaceAll('.', '.');
}

/// Short money label for cards: 285.700.000 -> "285,7 tr".
String formatCompact(num value) {
  if (value.abs() >= 1000000000) {
    return '${(value / 1000000000).toStringAsFixed(2).replaceAll('.', ',')} tỷ';
  }
  if (value.abs() >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1).replaceAll('.', ',')} tr';
  }
  return formatVnd(value);
}

/// 48000000 -> "48 triệu đ"
String formatMillion(num value) {
  if (value.abs() < 1000000) return formatDong(value);
  final millions = value / 1000000;
  final text = millions == millions.roundToDouble()
      ? millions.toStringAsFixed(0)
      : millions.toStringAsFixed(1).replaceAll('.', ',');
  return '$text triệu đ';
}

String formatDate(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d/$m/${date.year}';
}

String formatDayMonth(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d/$m';
}

String formatMonthYear(DateTime date) =>
    'Tháng ${date.month.toString().padLeft(2, '0')}/${date.year}';

String formatClock(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

String formatPercent(num value, {int decimals = 1}) =>
    '${value.toStringAsFixed(decimals).replaceAll('.', ',')}%';

String formatDecimal(num value, {int decimals = 2}) =>
    value.toStringAsFixed(decimals).replaceAll('.', ',');
