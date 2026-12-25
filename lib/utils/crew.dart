import 'format.dart';

/// The category whose work is counted in thousands of "دقات", the way the
/// company's sheet for this crew does it.
const crewCategory = 'الطقم';

const crewDefaultFactor = 36;

/// Column key mapped to its heading, in the order of the sheet.
const crewColumns = {
  'serial': 'م',
  'date': 'التاريخ',
  'shots': 'عدد الدقات بالألف',
  'statement': 'البيان',
  'shot_price': 'السعر',
  'admin': 'الإدارة',
  'total': 'الإجمالي',
  'note': 'ملاحظات',
};

/// Work rows with the cells of the sheet added. A line without a factor is a
/// plain item (tyre, grease, old balance) that only has a name and a total.
List<Map<String, Object?>> crewRows(List<Map<String, Object?>> works) {
  return [
    for (final (index, work) in works.indexed)
      {
        ...work,
        'serial': index + 1,
        'shots': work['factor'] == null
            ? ''
            : formatQuantity(work['qty'] as num),
        'statement': work['factor'] ?? work['description'],
        'shot_price': work['factor'] == null ? '' : work['price'],
        'admin': work['admin_fee'] == 0 ? '' : work['admin_fee'],
      },
  ];
}

/// Thousands of دقات worked in total.
double crewShots(Iterable<Map<String, Object?>> works) =>
    sumOf(works.where((work) => work['factor'] != null), 'qty');

/// The columns of a crew line, read from the note an earlier import wrote,
/// such as "6.85 ألف × 36 × 170 + إدارة 3000". Null for any other note.
Map<String, Object?>? crewColumnsFromNote(String note) {
  final match = RegExp(
    r'^([\d.]+) ألف × (\d+) × ([\d.]+)(?: \+ إدارة ([\d.]+))?$',
  ).firstMatch(note);
  if (match == null) return null;

  return {
    'qty': double.parse(match[1]!),
    'factor': double.parse(match[2]!),
    'price': double.parse(match[3]!),
    'admin_fee': double.parse(match[4] ?? '0'),
    'description': 'دقات',
    'note': '',
  };
}
