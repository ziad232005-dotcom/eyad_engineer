/// Parses a positive number typed with Western or Arabic digits.
/// Returns null when the text is not a number greater than zero.
double? parsePositiveNumber(String text) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  var normalized = text.trim().replaceAll('٫', '.');
  for (var digit = 0; digit < arabicDigits.length; digit++) {
    normalized = normalized.replaceAll(arabicDigits[digit], '$digit');
  }

  final value = double.tryParse(normalized);
  return value != null && value > 0 && value.isFinite ? value : null;
}
