
class CashItem {
  final String id;
  final String date;
  final String source;
  final String name;
  final double amount;
  final String type; // income / expense
  final String note;

  CashItem({
    required this.id,
    required this.date,
    required this.source,
    required this.name,
    required this.amount,
    required this.type,
    required this.note,
  });
}