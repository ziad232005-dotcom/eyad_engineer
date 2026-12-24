/// Money received and spent in one month.
class MonthTotals {
  MonthTotals(this.month);

  final DateTime month;
  double received = 0;
  double spent = 0;
}

/// The last [count] months ending with [now], oldest first.
List<MonthTotals> monthlyTotals({
  required List<Map<String, Object?>> payments,
  required List<Map<String, Object?>> expenses,
  required String companySource,
  required DateTime now,
  int count = 6,
}) {
  final months = [
    for (var back = count - 1; back >= 0; back--)
      MonthTotals(DateTime(now.year, now.month - back)),
  ];

  void add(Map<String, Object?> row, {required bool income}) {
    final date = DateTime.parse(row['date'] as String);
    for (final totals in months) {
      if (totals.month.year != date.year || totals.month.month != date.month) {
        continue;
      }
      final amount = row['amount'] as num;
      income ? totals.received += amount : totals.spent += amount;
    }
  }

  for (final payment in payments) {
    add(payment, income: payment['source'] == companySource);
  }
  for (final expense in expenses) {
    add(expense, income: false);
  }
  return months;
}
