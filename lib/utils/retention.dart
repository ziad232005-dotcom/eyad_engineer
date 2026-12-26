/// ضمان أعمال: the part of a work line that is owed but held back until the
/// job is accepted.
double heldRetention(Iterable<Map<String, Object?>> works) =>
    works.fold(0.0, (sum, work) => sum + (work['retention'] as num? ?? 0));

/// The amount held on a line for a [percent] typed by the user.
double retentionAmount(num total, double percent) =>
    (total * percent).roundToDouble() / 100;

/// The percent held on a line, as text for the edit form.
String retentionPercent(Map<String, Object?>? work) {
  final held = work?['retention'] as num? ?? 0;
  if (held == 0) return '';

  final percent = held * 100 / (work!['total'] as num);
  return percent.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}

/// The retention of a line, read from the note an earlier import wrote, such
/// as "الاخضر - ضمان أعمال 3800". Null for any other note.
Map<String, Object?>? retentionFromNote(String note) {
  final match = RegExp(r'(^| - )ضمان أعمال ([\d.]+)$').firstMatch(note);
  if (match == null) return null;

  return {
    'retention': double.parse(match[2]!),
    'note': note.substring(0, match.start),
  };
}
