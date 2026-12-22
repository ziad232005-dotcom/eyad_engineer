/// Formats money and quantities with up to two decimals.
String formatNumber(num value) {
  final text = value.toStringAsFixed(2);
  return text.endsWith('.00') ? text.substring(0, text.length - 3) : text;
}

String today() => DateTime.now().toString().split(' ').first;

double sumOf(Iterable<Map<String, Object?>> rows, String column) =>
    rows.fold(0.0, (sum, row) => sum + (row[column] as num));
