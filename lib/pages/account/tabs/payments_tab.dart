import 'package:flutter/material.dart';

import '../../../widgets/records_table.dart';

class PaymentsTab extends StatelessWidget {
  const PaymentsTab({
    super.key,
    required this.payments,
    required this.onAdd,
    this.onEdit,
    this.onDelete,
  });

  final List<Map<String, Object?>> payments;
  final VoidCallback onAdd;
  final void Function(Map<String, Object?> row)? onEdit;
  final void Function(Map<String, Object?> row)? onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        ElevatedButton(onPressed: onAdd, child: const Text('تسجيل دفعة')),
        Expanded(
          child: RecordsTable(
            columns: const {
              'date': 'التاريخ',
              'project': 'المشروع',
              'amount': 'المبلغ',
              'note': 'ملاحظات',
            },
            rows: payments,
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ),
      ],
    );
  }
}
