import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/format.dart';
import '../../widgets/dialogs.dart';

/// How the transfer of one person reads, or empty when not recorded.
String transferDetails(Map<String, Object?>? person) {
  final number = '${person?['transfer_number'] ?? ''}';
  if (number.isEmpty) return '';

  final method = '${person?['transfer_method'] ?? ''}';
  return method.isEmpty ? number : '$method - $number';
}

/// Phone and transfer number, with quick copy before making a transfer.
class ContactCard extends StatelessWidget {
  const ContactCard({super.key, required this.person, this.onEdit});

  final Map<String, Object?> person;
  final VoidCallback? onEdit;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: '${person['transfer_number']}'),
    );
    if (context.mounted) showMessage(context, 'رقم التحويل اتنسخ');
  }

  @override
  Widget build(BuildContext context) {
    final phone = '${person['phone'] ?? ''}';
    final transfer = transferDetails(person);
    final due = '${person['due_date'] ?? ''}';
    final wage = (person['daily_wage'] as num?) ?? 0;
    final extra = [
      if (due.isNotEmpty) 'ميعاد الدفع: $due',
      if (wage > 0) 'اليومية: ${formatNumber(wage)}',
    ];

    return Card(
      child: ListTile(
        title: Text('الموبايل: ${phone.isEmpty ? 'مش متسجل' : phone}'),
        subtitle: Text(
          [
            'التحويل: ${transfer.isEmpty ? 'مش متسجل' : transfer}',
            ...extra,
          ].join('\n'),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (transfer.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.copy),
                tooltip: 'نسخ رقم التحويل',
                onPressed: () => _copy(context),
              ),
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'تعديل البيانات',
                onPressed: onEdit,
              ),
          ],
        ),
      ),
    );
  }
}
