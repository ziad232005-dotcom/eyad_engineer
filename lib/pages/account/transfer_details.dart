/// How the transfer of one person reads, or empty when not recorded.
String transferDetails(Map<String, Object?>? person) {
  final number = '${person?['transfer_number'] ?? ''}';
  if (number.isEmpty) return '';

  final method = '${person?['transfer_method'] ?? ''}';
  return method.isEmpty ? number : '$method - $number';
}
