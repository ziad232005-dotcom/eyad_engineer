/// Whether a `yyyy-mm-dd` date is inside the range, both ends included.
/// A missing end leaves that side open.
bool isInRange(Object? date, DateTime? start, DateTime? end) {
  final day = DateTime.parse(date as String);
  return (start == null || !day.isBefore(start)) &&
      (end == null || !day.isAfter(end));
}

String formatDay(DateTime date) => '${date.day}/${date.month}/${date.year}';
