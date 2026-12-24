import 'package:flutter/material.dart';

import '../../../widgets/records_table.dart';

class PaymentsTab extends StatelessWidget {
  const PaymentsTab({
    super.key,
    required this.payments,
    required this.onAdd,
    this.onEdit,
    this.onDelete,
    required this.onReceipt,
    required this.onPicture,
  });

  final List<Map<String, Object?>> payments;
  final VoidCallback onAdd;
  final void Function(Map<String, Object?> row)? onEdit;
  final void Function(Map<String, Object?> row)? onDelete;
  final void Function(Map<String, Object?> row) onReceipt;
  final void Function(Map<String, Object?> row) onPicture;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ElevatedButton(
              onPressed: onAdd,
              child: const Text('تسجيل دفعة'),
            ),
          ),
        ),
        Expanded(
          child: RecordsTable(
            columns: const {
              'date': 'التاريخ',
              'project': 'المشروع',
              'amount': 'المبلغ',
              'note': 'ملاحظات',
              'proof': 'صورة التحويل',
            },
            actions: [
              RowAction(Icons.receipt, 'إيصال', onReceipt),
              RowAction(Icons.image, 'صورة التحويل', onPicture),
            ],
            rows: payments,
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ),
      ],
    );
  }
}
