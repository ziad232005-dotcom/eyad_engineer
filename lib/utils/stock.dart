/// The supplier categories that deliver materials, with the unit each one is
/// counted in.
const materialUnits = {
  'السن': 'متر مكعب',
  'الرمل': 'متر مكعب',
  'البودرة': 'طن',
  'الأسمنت': 'طن',
  'الطوب': 'ألف طوبة',
};

/// The delivery into the store that a supplier's [work] line stands for, or
/// null when [category] delivers no material.
Map<String, Object?>? stockEntry({
  required String category,
  required Map<String, Object?> work,
  required int workId,
  required String date,
}) {
  final unit = materialUnits[category];
  if (unit == null) return null;

  return {
    'date': date,
    'name': category,
    'unit': unit,
    'qty': work['qty'],
    'incoming': 1,
    'note': 'من حساب ${work['name']}',
    'work_id': workId,
  };
}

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
