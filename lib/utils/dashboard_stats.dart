import 'dues.dart';
import 'format.dart';
import 'mason.dart';

/// The money totals shown on the home page.
class MoneyStats {
  const MoneyStats({
    required this.cashBalance,
    required this.owedToUs,
    required this.weOwe,
    required this.received,
    required this.spent,
  });

  factory MoneyStats.from({
    required List<Map<String, Object?>> works,
    required List<Map<String, Object?>> payments,
    required List<Map<String, Object?>> expenses,
    required String companySource,
    List<Map<String, Object?>> openings = const [],
  }) {
    bool isIncome(Map<String, Object?> row) => row['source'] == companySource;

    final received = sumOf(payments.where(isIncome), 'amount');
    final paidOut = payments.where(
      (row) => !isIncome(row) && !isSheetDeduction(row),
    );
    final spent = sumOf(paidOut, 'amount') + sumOf(expenses, 'amount');

    var owedToUs = 0.0;
    var weOwe = 0.0;
    for (final due in calculateDues(
      [...works, ...openings],
      payments,
      companySource: companySource,
    )) {
      due.owedToUs ? owedToUs += due.amount : weOwe += due.amount;
    }

    return MoneyStats(
      cashBalance: received - spent,
      owedToUs: owedToUs,
      weOwe: weOwe,
      received: received,
      spent: spent,
    );
  }

  final double cashBalance;
  final double owedToUs;
  final double weOwe;
  final double received;
  final double spent;
}

/// How many different people of [source] have work dated in [month].
int activePeople(
  List<Map<String, Object?>> works, {
  required String source,
  required DateTime month,
}) {
  return works
      .where((work) {
        final date = DateTime.parse(work['date'] as String);
        return work['source'] == source &&
            date.year == month.year &&
            date.month == month.month;
      })
      .map((work) => work['name'])
      .toSet()
      .length;
}
