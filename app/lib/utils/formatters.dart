String formatQuantity(double value) => value.round().toString();

String formatCurrency(double value) {
  if (value >= 1000000000) {
    return '${(value / 1000000000).toStringAsFixed(1)} tỷ';
  }
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)} tr';
  }
  return value.round().toString();
}

