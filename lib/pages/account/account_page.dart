import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/data_service.dart';
import '../../services/whatsapp_service.dart';
import '../../utils/format.dart';
import '../../utils/parse_number.dart';
import '../../utils/projects.dart';
import '../../utils/whatsapp_number.dart';
import '../../widgets/dialogs.dart';
import '../people/source.dart';
import 'contact_card.dart';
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
  Map<String, Object?>? _person;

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

    if (mounted) {
      setState(() {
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
          'المشروع',
          choices: projectChoices(_projects),
          initial: '${existing?['project_id'] ?? ''}',
        ),
        FormFieldSpec('البيان', initial: '${existing?['description'] ?? ''}'),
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
        FormFieldSpec.date(
          'التاريخ',
          initial: '${existing?['date'] ?? today()}',
        ),
        FormFieldSpec.choice(
          'المشروع',
          choices: projectChoices(_projects),
          initial: '${existing?['project_id'] ?? ''}',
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

  Future<Uint8List> _statement() => buildStatement(
    name: widget.name,
    source: widget.source.label,
    works: _works,
    payments: _payments,
    transferDetails: transferDetails(_person),
  );

  Future<void> _print() =>
      guard(context, () async => printStatement(await _statement()));

  Future<void> _sendWhatsApp() => guard(context, () async {
    final number = whatsAppNumber('${_person?['phone'] ?? ''}');
    if (number == null) {
      throw const DataError('سجل رقم موبايل صحيح الأول');
    }

    final remaining = sumOf(_works, 'total') - sumOf(_payments, 'amount');
    await WhatsAppService.send(
      number: number,
      message:
          'كشف حساب ${widget.name} بتاريخ ${today()}\n'
          'المتبقي: ${formatNumber(remaining)}',
      fileName: '${widget.name} ${today()}',
      pdf: await _statement(),
    );
    if (mounted) {
      showMessage(context, 'في الشات اضغط Ctrl+V عشان ترفق الملف وابعت');
    }
  });

  Future<void> _editContact() async {
    final person = _person!;
    final values = await showFormDialog(
      context,
      title: 'بيانات التواصل والتحويل',
      fields: [
        FormFieldSpec('رقم الواتساب', initial: '${person['phone']}'),
        FormFieldSpec.choice(
          'طريقة التحويل',
          choices: const {
            '': 'غير محدد',
            'إنستاباي': 'إنستاباي',
            'محفظة إلكترونية': 'محفظة إلكترونية',
          },
          initial: '${person['transfer_method']}',
        ),
        FormFieldSpec(
          'رقم أو عنوان التحويل',
          initial: '${person['transfer_number']}',
        ),
      ],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final phone = values[0].trim();
      if (phone.isNotEmpty && whatsAppNumber(phone) == null) {
        throw const DataError('رقم الموبايل مش صحيح');
      }

      await DataService.updateContact(
        widget.source.label,
        person['id'] as int,
        phone: phone,
        transferMethod: values[1],
        transferNumber: values[2].trim(),
      );
      await _load();
    });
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
                icon: const Icon(Icons.send, color: Colors.green),
                tooltip: 'إرسال الكشف على واتساب',
                onPressed: _sendWhatsApp,
              ),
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
        body: Column(
          children: [
            if (_person != null)
              ContactCard(
                person: _person!,
                onEdit: Session.can(Permission.manageLists)
                    ? _editContact
                    : null,
              ),
            Expanded(
              child: TabBarView(
                children: [
                  WorkTab(
                    works: _works,
                    onAdd: _saveWork,
                    onEdit: _canEdit ? _saveWork : null,
                    onDelete: _canDelete
                        ? (row) =>
                              _delete(DataService.deleteWork, row['id'] as int)
                        : null,
                  ),
                  if (_seesPayments) ...[
                    PaymentsTab(
                      payments: _payments,
                      onAdd: _savePayment,
                      onEdit: _canEdit ? _savePayment : null,
                      onDelete: _canDelete
                          ? (row) => _delete(
                              DataService.deletePayment,
                              row['id'] as int,
                            )
                          : null,
                    ),
                    SummaryTab(works: _works, payments: _payments),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
