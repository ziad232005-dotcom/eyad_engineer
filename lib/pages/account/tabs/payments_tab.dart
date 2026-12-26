import 'package:flutter/material.dart';

import '../../../utils/mason.dart';
import '../../../widgets/records_table.dart';

class PaymentsTab extends StatelessWidget {
  const PaymentsTab({
    super.key,
    required this.payments,
    this.mason = false,
    required this.onAdd,
    this.onEdit,
    this.onDelete,
    required this.onReceipt,
    required this.onPicture,
  });

  final List<Map<String, Object?>> payments;
  final bool mason;
  final VoidCallback onAdd;
  final void Function(Map<String, Object?> row)? onEdit;
  final void Function(Map<String, Object?> row)? onDelete;
  final void Function(Map<String, Object?> row) onReceipt;
  final void Function(Map<String, Object?> row) onPicture;

  Map<String, Object?> _stored(Map<String, Object?> shown) =>
      payments.firstWhere((payment) => payment['id'] == shown['id']);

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
            columns: {
              if (mason) ...masonPaymentColumns,
              'date': 'التاريخ',
              'amount': 'المبلغ',
              'note': 'ملاحظات',
              'proof': 'صورة التحويل',
            },
            actions: [
              RowAction(Icons.receipt, 'إيصال', (r) => onReceipt(_stored(r))),
              RowAction(Icons.image, 'الصورة', (r) => onPicture(_stored(r))),
            ],
            rows: mason ? masonPaymentRows(payments) : payments,
            onEdit: onEdit == null ? null : (r) => onEdit!(_stored(r)),
            onDelete: onDelete,
          ),
        ),
      ],
    );
  }
}
