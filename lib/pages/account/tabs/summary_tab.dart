import 'package:flutter/material.dart';

import '../../../utils/format.dart';
import '../../../utils/mason.dart';
import '../../../utils/retention.dart';
import '../../../widgets/amount_card.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({
    super.key,
    required this.works,
    required this.payments,
    this.openingBalance = 0,
  });

  final List<Map<String, Object?>> works;
  final List<Map<String, Object?>> payments;
  final double openingBalance;

  @override
  Widget build(BuildContext context) {
    final deductions = sheetDeductions(payments);
    final totalWork = sumOf(works, 'total') - deductions;
    final totalPaid = sumOf(payments, 'amount') - deductions;
    final held = heldRetention(works);

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        AmountCard('إجمالي الكميات', sumOf(works, 'qty'), color: Colors.orange),
        AmountCard('إجمالي الحساب', totalWork, color: Colors.blue),
        if (openingBalance != 0) AmountCard('رصيد افتتاحي', openingBalance),
        AmountCard('المدفوع', totalPaid, color: Colors.green),
        if (held != 0) AmountCard('ضمان أعمال محجوز', held),
        AmountCard(
          'المتبقي',
          openingBalance + totalWork - totalPaid - held,
          color: Colors.red,
        ),
      ],
    );
  }
}
