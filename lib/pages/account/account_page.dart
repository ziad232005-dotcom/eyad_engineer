import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/api_service.dart';
import '../../utils/format.dart';
import '../../utils/parse_number.dart';
import '../../utils/projects.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/records_table.dart';
import '../people/source.dart';
import 'statement_pdf.dart';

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
  String _search = '';

  bool get _seesPayments => Session.can(Permission.recordPayments);

  double get _totalWork => sumOf(_works, 'total');
  double get _totalPaid => sumOf(_payments, 'amount');

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _isMine(Map<String, Object?> row) =>
      row['name'] == widget.name && row['source'] == widget.source.label;

  Future<void> _load() => guard(context, () async {
        final works = (await ApiService.getWorks()).where(_isMine).toList();
        final payments = _seesPayments
            ? (await ApiService.getPayments()).where(_isMine).toList()
            : <Map<String, Object?>>[];

        final projects = await ApiService.getProjects();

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
          ? await ApiService.addWork(data)
          : await ApiService.updateWork(existing['id'] as int, data);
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
          ? await ApiService.addPayment(data)
          : await ApiService.updatePayment(existing['id'] as int, data);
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

  Widget _workTab() {
    final query = _search.toLowerCase();
    final visible = _works
        .where((work) => '${work['description']} ${work['note']}'
            .toLowerCase()
            .contains(query))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'بحث',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _search = value),
          ),
        ),
        ElevatedButton(onPressed: _saveWork, child: const Text('إضافة شغل')),
        Expanded(
          child: RecordsTable(
            columns: const {
              'date': 'التاريخ',
              'project': 'المشروع',
              'description': 'البيان',
              'qty': 'الكمية',
              'price': 'السعر',
              'total': 'الإجمالي',
              'note': 'ملاحظات',
            },
            rows: visible,
            onEdit: Session.can(Permission.editRecords) ? _saveWork : null,
            onDelete: Session.can(Permission.deleteRecords)
                ? (row) => _delete(ApiService.deleteWork, row['id'] as int)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _paymentsTab() {
    return Column(
      children: [
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _savePayment,
          child: const Text('تسجيل دفعة'),
        ),
        Expanded(
          child: RecordsTable(
            columns: const {
              'date': 'التاريخ',
              'project': 'المشروع',
              'amount': 'المبلغ',
              'note': 'ملاحظات',
            },
            rows: _payments,
            onEdit: Session.can(Permission.editRecords) ? _savePayment : null,
            onDelete: Session.can(Permission.deleteRecords)
                ? (row) => _delete(ApiService.deletePayment, row['id'] as int)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _summaryTab() {
    Widget line(String title, double value, Color color) => Card(
          child: ListTile(
            title: Text(title),
            trailing: Text(
              formatNumber(value),
              style: TextStyle(color: color, fontSize: 18),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        line('إجمالي الكميات', sumOf(_works, 'qty'), Colors.orange),
        line('إجمالي الحساب', _totalWork, Colors.blue),
        line('المدفوع', _totalPaid, Colors.green),
        line('المتبقي', _totalWork - _totalPaid, Colors.red),
      ],
    );
  }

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
            _workTab(),
            if (_seesPayments) ...[_paymentsTab(), _summaryTab()],
          ],
        ),
      ),
    );
  }
}
