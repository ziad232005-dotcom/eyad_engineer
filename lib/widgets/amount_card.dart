import 'package:flutter/material.dart';

import '../utils/format.dart';

/// A titled amount on its own row.
class AmountCard extends StatelessWidget {
  const AmountCard(this.title, this.amount, {super.key, this.color});

  final String title;
  final double amount;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          formatNumber(amount),
          style: TextStyle(color: color, fontSize: 18),
        ),
      ),
    );
  }
}
