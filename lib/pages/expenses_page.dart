import 'package:flutter/material.dart';

import '../security/permissions.dart';
import '../services/data_service.dart';
import '../utils/format.dart';
import '../utils/parse_number.dart';
import '../widgets/dialogs.dart';
import '../widgets/records_table.dart';

/// Costs that do not belong to a worker or a supplier.
class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  List<Map<String, Object?>> _expenses = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final expenses = await DataService.getExpenses();
    if (mounted) setState(() => _expenses = expenses);
  });

  Future<void> _save([Map<String, Object?>? existing]) async {
    final values = await showFormPage(
      context,
      title: existing == null ? 'إضافة مصروف' : 'تعديل مصروف',
      fields: [
        FormFieldSpec.date(
          'التاريخ',
          initial: '${existing?['date'] ?? today()}',
        ),
        FormFieldSpec('المبلغ', initial: '${existing?['amount'] ?? ''}'),
        FormFieldSpec('البيان', initial: '${existing?['note'] ?? ''}'),
      ],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final amount = parsePositiveNumber(values[1]);
      final note = values[2].trim();
      if (amount == null || note.isEmpty) {
        throw const DataError('اكتب مبلغ صحيح والبيان');
      }

      final data = {'date': values[0], 'amount': amount, 'note': note};
      existing == null
          ? await DataService.addExpense(data)
          : await DataService.updateExpense(existing['id'] as int, data);
      await _load();
    });
  }

  Future<void> _delete(int id) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await DataService.deleteExpense(id);
      await _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المصروفات العامة'),
        actions: [IconButton(icon: const Icon(Icons.add), onPressed: _save)],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'الإجمالي: ${formatNumber(sumOf(_expenses, 'amount'))}',
              style: const TextStyle(fontSize: 18),
            ),
          ),
          Expanded(
            child: RecordsTable(
              columns: const {
                'date': 'التاريخ',
                'note': 'البيان',
                'amount': 'المبلغ',
              },
              rows: _expenses,
              onEdit: Session.can(Permission.editRecords) ? _save : null,
              onDelete: Session.can(Permission.deleteRecords)
                  ? (row) => _delete(row['id'] as int)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
