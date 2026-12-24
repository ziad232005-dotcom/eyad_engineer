/// How much of one material is in the store.
class Stock {
  const Stock(this.name, this.unit, this.qty);

  final String name;
  final String unit;
  final double qty;
}

/// Incoming minus outgoing for every material and unit.
List<Stock> stockBalances(List<Map<String, Object?>> movements) {
  final balances = <(String, String), double>{};

  for (final movement in movements) {
    final key = (movement['name'] as String, movement['unit'] as String);
    final qty = (movement['qty'] as num).toDouble();
    balances[key] =
        (balances[key] ?? 0) + (movement['incoming'] == 1 ? qty : -qty);
  }

  return [
    for (final MapEntry(key: (name, unit), value: qty) in balances.entries)
      Stock(name, unit, qty),
  ];
}
