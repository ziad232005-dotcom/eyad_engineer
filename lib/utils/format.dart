/// Formats money with up to two decimals and thousands separators.
String formatNumber(num value) {
  final text = value.toStringAsFixed(2);
  return _grouped(
    text.endsWith('.00') ? text.substring(0, text.length - 3) : text,
  );
}

/// Formats a quantity, which may need three decimals (9.378 thousand).
String formatQuantity(num value) =>
    _grouped(value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), ''));

/// Puts a comma between every three digits of the whole part.
String _grouped(String number) {
  final dot = number.indexOf('.');
  final end = dot < 0 ? number.length : dot;
  final whole = number
      .substring(0, end)
      .replaceAll(RegExp(r'\B(?=(\d{3})+$)'), ',');
  return '$whole${number.substring(end)}';
}

String today() => DateTime.now().toString().split(' ').first;

double sumOf(Iterable<Map<String, Object?>> rows, String column) =>
    rows.fold(0.0, (sum, row) => sum + (row[column] as num));
