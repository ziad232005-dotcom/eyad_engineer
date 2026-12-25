/// Parses a positive number typed with Western or Arabic digits.
/// Returns null when the text is not a number greater than zero.
double? parsePositiveNumber(String text) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  var normalized = text.trim().replaceAll('٫', '.');
  for (var digit = 0; digit < arabicDigits.length; digit++) {
    normalized = normalized.replaceAll(arabicDigits[digit], '$digit');
  }

  // Commas are accepted only as thousands separators, so that "12,5" is
  // rejected instead of being read as 125.
  normalized = normalized.replaceAll('٬', ',');
  if (RegExp(r'^\d{1,3}(,\d{3})+(\.\d+)?$').hasMatch(normalized)) {
    normalized = normalized.replaceAll(',', '');
  }

  final value = double.tryParse(normalized);
  return value != null && value > 0 && value.isFinite ? value : null;
}
