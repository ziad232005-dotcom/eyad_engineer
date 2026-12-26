import 'dart:math';

import 'stock.dart';

/// The materials that go into the bricks.
final mixMaterials = [
  for (final name in materialUnits.keys)
    if (name != 'الطوب') name,
];

/// How much of [name] is in the store, in the unit its suppliers deliver.
double stockOf(List<Stock> stocks, String name) => stocks
    .where((s) => s.name == name && s.unit == materialUnits[name])
    .fold(0.0, (sum, stock) => sum + stock.qty);

/// Thousands of bricks the store is enough for, when a thousand takes the
/// amounts of [mix]. The material that runs out first decides. Null when no
/// mix was entered.
double? bricksFrom(List<Stock> stocks, Map<String, double> mix) {
  if (mix.isEmpty) return null;

  return mix.entries
      .map((part) => max(0.0, stockOf(stocks, part.key)) / part.value)
      .reduce(min);
}
