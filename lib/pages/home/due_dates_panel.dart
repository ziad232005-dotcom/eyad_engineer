import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/due_dates.dart';
import '../../utils/format.dart';
import '../../widgets/panel.dart';
import '../../widgets/simple_table.dart';
import '../account/account_link.dart';
import '../people/source.dart';

/// Payments whose date has arrived, each opening its account.
class DueDatesPanel extends StatelessWidget {
  const DueDatesPanel({
    super.key,
    required this.dueDates,
    required this.onOpenPayroll,
    required this.onChanged,
  });

  final List<DueDate> dueDates;
  final VoidCallback onOpenPayroll;

  /// Called after an account was open, since it may have been paid.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'مواعيد مستحقة',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: onOpenPayroll,
                  child: const Text('كشف المستحقات'),
                ),
              ],
            ),
          ),
          if (dueDates.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'مفيش مواعيد مستحقة',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else
            SimpleTable(
              headers: const ['الاسم', 'النوع', 'الميعاد', 'المبلغ'],
              rows: [
                for (final item in dueDates)
                  [
                    AccountLink(
                      name: item.due.name,
                      source: Source.fromLabel(item.due.source),
                      onClosed: onChanged,
                    ),
                    Text(item.due.source),
                    Text(
                      item.date,
                      style: const TextStyle(color: AppColors.warning),
                    ),
                    Text('${formatNumber(item.due.amount)} ج.م'),
                  ],
              ],
            ),
        ],
      ),
    );
  }
}
