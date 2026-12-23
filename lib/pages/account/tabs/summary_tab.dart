import 'package:flutter/material.dart';

import '../../../utils/format.dart';
import '../../../widgets/amount_card.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.works, required this.payments});

  final List<Map<String, Object?>> works;
  final List<Map<String, Object?>> payments;

  @override
  Widget build(BuildContext context) {
    final totalWork = sumOf(works, 'total');
    final totalPaid = sumOf(payments, 'amount');

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        AmountCard('إجمالي الكميات', sumOf(works, 'qty'), color: Colors.orange),
        AmountCard('إجمالي الحساب', totalWork, color: Colors.blue),
        AmountCard('المدفوع', totalPaid, color: Colors.green),
        AmountCard('المتبقي', totalWork - totalPaid, color: Colors.red),
      ],
    );
  }
}
