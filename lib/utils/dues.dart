/// An unsettled balance with one worker, supplier or company.
class Due {
  const Due(this.name, this.source, this.amount, {required this.owedToUs});

  final String name;
  final String source;
  final double amount;
  final bool owedToUs;
}

/// Whether a `yyyy-mm-dd` payment date has arrived. Empty means no date.
bool isDue(String dueDate, String today) =>
    dueDate.isNotEmpty && dueDate.compareTo(today) <= 0;

/// Balances from work and payments, largest first. Retention is not due yet,
/// so it is left out.
///
/// A company owes us for unpaid work, while we owe workers and suppliers.
/// Paying more than the work is worth reverses the direction.
List<Due> calculateDues(
  List<Map<String, Object?>> works,
  List<Map<String, Object?>> payments, {
  required String companySource,
}) {
  final balances = <(String, String), double>{};

  void add(Map<String, Object?> row, num amount) {
    final key = (row['name'] as String, row['source'] as String);
    balances[key] = (balances[key] ?? 0) + amount;
  }

  for (final work in works) {
    add(work, (work['total'] as num) - (work['retention'] as num? ?? 0));
  }
  for (final payment in payments) {
    add(payment, -(payment['amount'] as num));
  }

  return [
    for (final MapEntry(key: (name, source), value: balance)
        in balances.entries)
      // Ignores rounding leftovers smaller than a piastre.
      if (balance.abs() >= 0.005)
        Due(
          name,
          source,
          balance.abs(),
          owedToUs: (source == companySource) == (balance > 0),
        ),
  ]..sort((a, b) => b.amount.compareTo(a.amount));
}
