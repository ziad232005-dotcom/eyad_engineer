import 'format.dart';
import 'retention.dart';

/// What one worker or supplier is still owed.
class PayrollLine {
  const PayrollLine(
    this.name,
    this.source,
    this.total,
    this.paid, [
    this.held = 0,
  ]);

  final String name;
  final String source;
  final double total;
  final double paid;

  /// Retention, owed later.
  final double held;

  /// What is due now.
  double get remaining => total - paid - held;
}

/// Everyone of [sources] with money still owed to them, ordered by section and
/// then name. [openings] are old balances from before the app.
List<PayrollLine> buildPayroll({
  required List<Map<String, Object?>> works,
  required List<Map<String, Object?>> openings,
  required List<Map<String, Object?>> payments,
  required List<String> sources,
}) {
  (String, String) keyOf(Map<String, Object?> row) =>
      (row['source'] as String, row['name'] as String);

  final totals = <(String, String), double>{};
  final paid = <(String, String), double>{};

  for (final row in [...openings, ...works]) {
    totals[keyOf(row)] = (totals[keyOf(row)] ?? 0) + (row['total'] as num);
  }
  for (final row in payments) {
    paid[keyOf(row)] = (paid[keyOf(row)] ?? 0) + (row['amount'] as num);
  }

  double heldFor((String, String) key) =>
      heldRetention(works.where((work) => keyOf(work) == key));

  final lines = [
    for (final MapEntry(key: key, value: total) in totals.entries)
      if (sources.contains(key.$1))
        PayrollLine(key.$2, key.$1, total, paid[key] ?? 0, heldFor(key)),
  ];
  // Ignores rounding leftovers smaller than a piastre.
  lines.removeWhere((line) => line.remaining < 0.005);

  return lines..sort((a, b) {
    final bySource = sources
        .indexOf(a.source)
        .compareTo(sources.indexOf(b.source));
    return bySource != 0 ? bySource : a.name.compareTo(b.name);
  });
}

/// Whether the sheet needs its retention column, beside the amounts.
bool holdsRetention(List<PayrollLine> lines) =>
    lines.any((line) => line.held != 0);

List<String> payrollHeaders(List<PayrollLine> lines) => [
  'الاسم',
  'النوع',
  'المتبقي',
  if (holdsRetention(lines)) 'ضمان أعمال',
  '',
];

/// The table rows as text, ending with the grand total. The amount is what is
/// still owed, and the last column is left empty to be written by hand.
List<List<String>> payrollRows(List<PayrollLine> lines) {
  final holds = holdsRetention(lines);
  final grandTotal = lines.fold(0.0, (sum, line) => sum + line.remaining);
  final grandHeld = lines.fold(0.0, (sum, line) => sum + line.held);

  return [
    for (final line in lines)
      [
        line.name,
        line.source,
        formatNumber(line.remaining),
        if (holds) line.held == 0 ? '' : formatNumber(line.held),
        '',
      ],
    [
      'الإجمالي الكلي',
      '',
      formatNumber(grandTotal),
      if (holds) formatNumber(grandHeld),
      '',
    ],
  ];
}
