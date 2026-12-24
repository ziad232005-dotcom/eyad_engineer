import 'dues.dart';

/// A balance whose payment date has arrived.
class DueDate {
  const DueDate(this.due, this.date);

  final Due due;
  final String date;
}

/// The unsettled balances whose date is today or earlier, oldest first.
List<DueDate> arrivedDueDates(
  List<Map<String, Object?>> accounts,
  List<Due> dues,
  String today,
) {
  final dates = {
    for (final account in accounts)
      (account['name'] as String, account['source'] as String):
          account['due_date'] as String,
  };

  return [
    for (final due in dues)
      if (isDue(dates[(due.name, due.source)] ?? '', today))
        DueDate(due, dates[(due.name, due.source)]!),
  ]..sort((a, b) => a.date.compareTo(b.date));
}
