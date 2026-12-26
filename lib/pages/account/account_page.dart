import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/data_service.dart';
import '../../services/whatsapp_service.dart';
import '../../utils/crew.dart';
import '../../utils/format.dart';
import '../../utils/parse_number.dart';
import '../../utils/projects.dart';
import '../../utils/retention.dart';
import '../../utils/whatsapp_number.dart';
import '../../widgets/dialogs.dart';
import '../people/source.dart';
import 'account_header.dart';
import 'account_totals.dart';
import 'crew_work_dialog.dart';
import 'edit_account_dialog.dart';
import 'payment_actions.dart';
import 'pdf_common.dart';
import 'statement_pdf.dart';
import 'tabs/payments_tab.dart';
import 'tabs/summary_tab.dart';
import 'tabs/work_tab.dart';
import 'transfer_details.dart';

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
  Map<String, Object?>? _person;
  String _category = '';

  bool get _isCrew => _category == crewCategory;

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
    final person = _seesPayments
        ? await DataService.getPerson(widget.source.label, widget.name)
        : null;
    final category = await DataService.getCategory(
      widget.source.label,
      widget.name,
    );

    if (mounted) {
      setState(() {
        _category = category;
        _projects = projects;
        _person = person;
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
        FormFieldSpec.date(
          'التاريخ',
          initial: '${existing?['date'] ?? today()}',
        ),
        FormFieldSpec.choice(
          'الموقع',
          choices: projectChoices(_projects),
          initial: initialProject(_projects, existing),
        ),
        FormFieldSpec('البيان', initial: '${existing?['description'] ?? ''}'),
        FormFieldSpec('الكمية', initial: '${existing?['qty'] ?? ''}'),
        FormFieldSpec('السعر', initial: '${existing?['price'] ?? ''}'),
        FormFieldSpec('ملاحظات', initial: '${existing?['note'] ?? ''}'),
        FormFieldSpec('ضمان أعمال %', initial: retentionPercent(existing)),
      ],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final qty = parsePositiveNumber(values[3]);
      final price = parsePositiveNumber(values[4]);
      if (qty == null || price == null) throw _invalidNumber;
      final noRetention = ['', '0'].contains(values[6].trim());
      final percent = noRetention ? 0.0 : parsePositiveNumber(values[6]);
      if (percent == null || percent > 100) {
        throw const DataError('نسبة الضمان من 0 لحد 100');
      }

      final data = {
        'date': values[0],
        'project_id': int.tryParse(values[1]),
        'desc': values[2],
        'qty': qty,
        'price': price,
        'note': values[5],
        'retention': retentionAmount(qty * price, percent),
        'name': widget.name,
        'source': widget.source.label,
      };
      existing == null
          ? await DataService.addWork(data)
          : await DataService.updateWork(existing['id'] as int, data);
      await _load();
    });
  }

  Future<void> _saveCrewWork([Map<String, Object?>? existing]) =>
      guard(context, () async {
        final values = await showCrewWorkDialog(
          context,
          projects: _projects,
          existing: existing,
        );
        if (values == null) return;

        final data = {
          ...values,
          'name': widget.name,
          'source': widget.source.label,
        };
        existing == null
            ? await DataService.addWork(data)
            : await DataService.updateWork(existing['id'] as int, data);
        await _load();
      });

  /// Crew lines have their own columns; every other line is edited as usual.
  void _editWork(Map<String, Object?> row) =>
      row['factor'] == null ? _saveWork(row) : _saveCrewWork(row);

  Future<void> _savePayment([Map<String, Object?>? existing]) async {
    final values = await showFormDialog(
      context,
      title: existing == null ? 'تسجيل دفعة' : 'تعديل دفعة',
      fields: [
        FormFieldSpec.date(
          'التاريخ',
          initial: '${existing?['date'] ?? today()}',
        ),
        FormFieldSpec.choice(
          'الموقع',
          choices: projectChoices(_projects),
          initial: initialProject(_projects, existing),
        ),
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

  Future<void> _releaseRetention() => guard(context, () async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('فك ضمان الأعمال'),
        content: Text(
          'مبلغ ${formatNumber(heldRetention(_works))} ج.م هيبقى مستحق دلوقتي',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('فك الضمان'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await DataService.releaseRetention(widget.source.label, widget.name);
    await _load();
  });

  double get _openingBalance =>
      (_person?['opening_balance'] as num?)?.toDouble() ?? 0;

  Future<Uint8List> _statement() => buildStatement(
    name: widget.name,
    source: widget.source.label,
    works: _works,
    payments: _payments,
    transferDetails: transferDetails(_person),
    openingBalance: _openingBalance,
    crew: _isCrew,
  );

  Future<void> _print() =>
      guard(context, () async => printPdf(await _statement()));

  Future<void> _sendWhatsApp() => guard(context, () async {
    final number = whatsAppNumber('${_person?['phone'] ?? ''}');
    if (number == null) {
      throw const DataError('سجل رقم موبايل صحيح الأول');
    }

    final held = heldRetention(_works);
    final remaining =
        _openingBalance +
        sumOf(_works, 'total') -
        sumOf(_payments, 'amount') -
        held;
    await WhatsAppService.send(
      number: number,
      message:
          'كشف حساب ${widget.name} بتاريخ ${today()}\n'
          'المتبقي: ${formatNumber(remaining)}'
          '${held == 0 ? '' : '\nضمان أعمال محجوز: ${formatNumber(held)}'}',
      fileName: '${widget.name} ${today()}',
      pdf: await _statement(),
    );
    if (mounted) {
      showMessage(context, 'في الشات اضغط Ctrl+V عشان ترفق الملف وابعت');
    }
  });

  Future<void> _editAccount() => guard(context, () async {
    if (await editAccount(context, widget.source, _person!)) await _load();
  });

  Future<void> _attachPicture(Map<String, Object?> payment) async {
    if (await handleTransferPicture(context, payment['id'] as int)) {
      await _load();
    }
  }

  Widget _tabs() {
    return TabBarView(
      children: [
        WorkTab(
          works: _works,
          crew: _isCrew,
          onAdd: _isCrew ? _saveCrewWork : _saveWork,
          onAddItem: _isCrew ? _saveWork : null,
          onRelease: _canEdit && heldRetention(_works) != 0
              ? _releaseRetention
              : null,
          onEdit: _canEdit ? _editWork : null,
          onDelete: _canDelete
              ? (row) => _delete(DataService.deleteWork, row['id'] as int)
              : null,
        ),
        if (_seesPayments) ...[
          PaymentsTab(
            payments: _payments,
            onAdd: _savePayment,
            onReceipt: (row) => handleReceipt(
              context,
              name: widget.name,
              source: widget.source,
              person: _person,
              payment: row,
            ),
            onPicture: _attachPicture,
            onEdit: _canEdit ? _savePayment : null,
            onDelete: _canDelete
                ? (row) => _delete(DataService.deletePayment, row['id'] as int)
                : null,
          ),
          SummaryTab(
            works: _works,
            payments: _payments,
            openingBalance: _openingBalance,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _seesPayments ? 3 : 1,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              AccountHeader(
                name: widget.name,
                source: widget.source,
                person: _person,
                onEdit: _person != null && Session.can(Permission.manageLists)
                    ? _editAccount
                    : null,
                onSend: _seesPayments ? _sendWhatsApp : null,
                onPrint: _seesPayments ? _print : null,
              ),
              if (_seesPayments)
                AccountTotals(
                  source: widget.source,
                  work: sumOf(_works, 'total'),
                  paid: sumOf(_payments, 'amount'),
                  openingBalance: _openingBalance,
                  held: heldRetention(_works),
                ),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  const Tab(text: 'الشغل'),
                  if (_seesPayments) ...const [
                    Tab(text: 'المدفوعات'),
                    Tab(text: 'الملخص'),
                  ],
                ],
              ),
              Expanded(child: _tabs()),
            ],
          ),
        ),
      ),
    );
  }
}
