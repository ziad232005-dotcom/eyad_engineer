/// Converts a typed phone number to the international digits WhatsApp expects.
/// A local Egyptian mobile such as 010... gets the country code 20.
/// Returns null when the text cannot be a phone number.
String? whatsAppNumber(String text) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  var digits = text.replaceAll(RegExp(r'[\s\-()]'), '');
  for (var i = 0; i < arabicDigits.length; i++) {
    digits = digits.replaceAll(arabicDigits[i], '$i');
  }

  if (digits.startsWith('+')) {
    digits = digits.substring(1);
  } else if (digits.startsWith('00')) {
    digits = digits.substring(2);
  } else if (RegExp(r'^01\d{9}$').hasMatch(digits)) {
    digits = '20${digits.substring(1)}';
  }

  return RegExp(r'^[1-9]\d{9,14}$').hasMatch(digits) ? digits : null;
}
