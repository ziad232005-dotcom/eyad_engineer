import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../utils/format.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/page_header.dart';
import '../people/source.dart';
import 'transfer_details.dart';

/// The name, contact details and main buttons of one account.
class AccountHeader extends StatelessWidget {
  const AccountHeader({
    super.key,
    required this.name,
    required this.source,
    this.person,
    this.onEdit,
    this.onSend,
    this.onPrint,
  });

  final String name;
  final Source source;

  /// Null for roles that may not see contact details.
  final Map<String, Object?>? person;
  final VoidCallback? onEdit;
  final VoidCallback? onSend;
  final VoidCallback? onPrint;

  String _details() {
    final person = this.person;
    if (person == null) return source.label;

    final phone = '${person['phone'] ?? ''}';
    final transfer = transferDetails(person);
    final due = '${person['due_date'] ?? ''}';
    final wage = (person['daily_wage'] as num?) ?? 0;

    return [
      source.label,
      'الموبايل: ${phone.isEmpty ? 'مش متسجل' : phone}',
      'التحويل: ${transfer.isEmpty ? 'مش متسجل' : transfer}',
      if (due.isNotEmpty) 'ميعاد الدفع: $due',
      if (wage > 0) 'اليومية: ${formatNumber(wage)}',
    ].join('  |  ');
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: '${person!['transfer_number']}'),
    );
    if (context.mounted) showMessage(context, 'رقم التحويل اتنسخ');
  }

  @override
  Widget build(BuildContext context) {
    return PageHeader(
      title: name,
      subtitle: _details(),
      actions: [
        if (transferDetails(person).isNotEmpty)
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
        if (onSend != null)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.positive,
            ),
            icon: const Icon(Icons.send),
            label: const Text('إرسال على واتساب'),
            onPressed: onSend,
          ),
        if (onPrint != null)
          OutlinedButton.icon(
            icon: const Icon(Icons.print),
            label: const Text('طباعة الكشف'),
            onPressed: onPrint,
          ),
      ],
    );
  }
}
