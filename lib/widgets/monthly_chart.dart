import 'dart:math';

import 'package:flutter/material.dart';

import '../utils/format.dart';
import '../utils/monthly_totals.dart';

/// Two bars per month: money received and money spent.
class MonthlyChart extends StatelessWidget {
  const MonthlyChart({super.key, required this.months});

  final List<MonthTotals> months;

  static const _height = 160.0;

  @override
  Widget build(BuildContext context) {
    final highest = months.fold(
      1.0,
      (value, m) => max(value, max(m.received, m.spent)),
    );

    Widget bar(double amount, Color color) => Tooltip(
      message: formatNumber(amount),
      child: Container(
        width: 18,
        height: _height * amount / highest,
        color: color,
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Text('آخر 6 شهور (أخضر: مقبوض، أحمر: مصروف)'),
            const SizedBox(height: 12),
            SizedBox(
              height: _height + 30,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final m in months)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            bar(m.received, Colors.green),
                            const SizedBox(width: 3),
                            bar(m.spent, Colors.redAccent),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('${m.month.month}/${m.month.year}'),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
