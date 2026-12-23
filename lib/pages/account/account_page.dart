import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/data_service.dart';
import '../../utils/format.dart';
import '../../utils/parse_number.dart';
import '../../utils/projects.dart';
import '../../widgets/dialogs.dart';
import '../people/source.dart';
import 'statement_pdf.dart';
import 'tabs/payments_tab.dart';
import 'tabs/summary_tab.dart';
import 'tabs/work_tab.dart';

/// Work, payments and balance of one worker, supplier or company.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key, required this.name, required this.source});

  final String name;
  final Source source;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  static const _invalidNumber = DataError('اكتب رقم صحيح أكبر من صفر');

  List<Map<String, Object?>> _works = [];
  List<Map<String, Object?>> _payments = [];
  List<Map<String, Object?>> _projects = [];

  bool get _seesPayments => Session.can(Permission.recordPayments);
  bool get _canEdit => Session.can(Permission.editRecords);
  bool get _canDelete => Session.can(Permission.deleteRecords);

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _isMine(Map<String, Object?> row) =>
      row['name'] == widget.name && row['source'] == widget.source.label;

  Future<void> _load() => guard(context, () async {
        final works = (await DataService.getWorks()).where(_isMine).toList();
        final payments = _seesPayments
            ? (await DataService.getPayments()).where(_isMine).toList()
            : <Map<String, Object?>>[];

        final projects = await DataService.getProjects();

        if (mounted) {
          setState(() {
            _projects = projects;
            _works = withProjectNames(works, projects);
            _payments = withProjectNames(payments, projects);
          });
        }
      });

  Future<void> _saveWork([Map<String, Object?>? existing]) async {
    final values = await showFormDialog(
      context,
      title: existing == null ? 'إضافة شغل' : 'تعديل شغل',
      fields: [
        FormFieldSpec.date('التاريخ',
            initial: '${existing?['date'] ?? today()}'),
        FormFieldSpec.choice('المشروع',
            choices: projectChoices(_projects),
            initial: '${existing?['project_id'] ?? ''}'),
        FormFieldSpec('البيان',
            initial: '${existing?['description'] ?? ''}'),
        FormFieldSpec('الكمية', initial: '${existing?['qty'] ?? ''}'),
        FormFieldSpec('السعر', initial: '${existing?['price'] ?? ''}'),
        FormFieldSpec('ملاحظات', initial: '${existing?['note'] ?? ''}'),
      ],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final qty = parsePositiveNumber(values[3]);
      final price = parsePositiveNumber(values[4]);
      if (qty == null || price == null) throw _invalidNumber;

      final data = {
        'date': values[0],
        'project_id': int.tryParse(values[1]),
        'desc': values[2],
        'qty': qty,
        'price': price,
        'note': values[5],
        'name': widget.name,
        'source': widget.source.label,
      };
      existing == null
          ? await DataService.addWork(data)
          : await DataService.updateWork(existing['id'] as int, data);
      await _load();
    });
  }

  Future<void> _savePayment([Map<String, Object?>? existing]) async {
    final values = await showFormDialog(
      context,
      title: existing == null ? 'تسجيل دفعة' : 'تعديل دفعة',
      fields: [
        FormFieldSpec.date('التاريخ',
            initial: '${existing?['date'] ?? today()}'),
        FormFieldSpec.choice('المشروع',
            choices: projectChoices(_projects),
            initial: '${existing?['project_id'] ?? ''}'),
        FormFieldSpec('المبلغ', initial: '${existing?['amount'] ?? ''}'),
        FormFieldSpec('ملاحظات', initial: '${existing?['note'] ?? ''}'),
      ],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final amount = parsePositiveNumber(values[2]);
      if (amount == null) throw _invalidNumber;

      final data = {
        'date': values[0],
        'project_id': int.tryParse(values[1]),
        'amount': amount,
        'note': values[3],
        'name': widget.name,
        'source': widget.source.label,
      };
      existing == null
          ? await DataService.addPayment(data)
          : await DataService.updatePayment(existing['id'] as int, data);
      await _load();
    });
  }

  Future<void> _delete(Future<bool> Function(int) delete, int id) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await delete(id);
      await _load();
    });
  }

  Future<void> _print() => guard(
        context,
        () => printStatement(
          name: widget.name,
          source: widget.source.label,
          works: _works,
          payments: _payments,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _seesPayments ? 3 : 1,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.name),
          actions: [
            if (_seesPayments)
              IconButton(
                icon: const Icon(Icons.print),
                tooltip: 'طباعة كشف حساب',
                onPressed: _print,
              ),
          ],
          bottom: TabBar(
            tabs: [
              const Tab(text: 'الشغل'),
              if (_seesPayments) ...const [
                Tab(text: 'المدفوعات'),
                Tab(text: 'الملخص'),
              ],
            ],
          ),
        ),
        body: TabBarView(
          children: [
            WorkTab(
              works: _works,
              onAdd: _saveWork,
              onEdit: _canEdit ? _saveWork : null,
              onDelete: _canDelete
                  ? (row) => _delete(DataService.deleteWork, row['id'] as int)
                  : null,
            ),
            if (_seesPayments) ...[
              PaymentsTab(
                payments: _payments,
                onAdd: _savePayment,
                onEdit: _canEdit ? _savePayment : null,
                onDelete: _canDelete
                    ? (row) =>
                        _delete(DataService.deletePayment, row['id'] as int)
                    : null,
              ),
              SummaryTab(works: _works, payments: _payments),
            ],
          ],
        ),
      ),
    );
  }
}
