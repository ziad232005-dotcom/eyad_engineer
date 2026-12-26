import 'package:flutter/material.dart';

import '../../services/data_service.dart';
import '../../services/site_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/format.dart';
import '../../utils/parse_number.dart';
import '../../utils/payroll.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/page_header.dart';
import '../../widgets/panel.dart';
import '../../widgets/simple_table.dart';
import '../account/account_link.dart';
import '../account/pdf_common.dart';
import '../account/send_pdf.dart';
import '../people/source.dart';
import 'payroll_pdf.dart';

/// All workers and suppliers who are owed money, on one page.
class PayrollPage extends StatefulWidget {
  const PayrollPage({super.key});

  @override
  State<PayrollPage> createState() => _PayrollPageState();
}

class _PayrollPageState extends State<PayrollPage> {
  List<PayrollLine> _lines = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final lines = buildPayroll(
      works: await DataService.getWorks(),
      openings: await DataService.getAccounts(),
      payments: await DataService.getPayments(),
      sources: [Source.workers.label, Source.suppliers.label],
    );
    if (mounted) setState(() => _lines = lines);
  });

  /// Changes to the sheet only: the amount written for someone, and who is
  /// left out of it. The accounts themselves are not touched.
  final _amounts = <(String, String), double>{};
  final _removed = <(String, String)>{};

  static (String, String) _key(PayrollLine line) => (line.source, line.name);

  List<PayrollLine> get _sheet => [
    for (final line in _lines)
      if (!_removed.contains(_key(line)))
        if (_amounts[_key(line)] case final amount?)
          PayrollLine(
            line.name,
            line.source,
            amount + line.paid + line.held,
            line.paid,
            line.held,
          )
        else
          line,
  ];

  Future<void> _editAmount(PayrollLine line) async {
    final values = await showFormPage(
      context,
      title: 'تعديل مبلغ ${line.name} في الكشف',
      fields: [FormFieldSpec('المبلغ', initial: '${line.remaining}')],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final amount = parsePositiveNumber(values.first);
      if (amount == null) throw const DataError('اكتب رقم صحيح أكبر من صفر');
      setState(() => _amounts[_key(line)] = amount);
    });
  }

  Future<void> _print() =>
      guard(context, () async => printPdf(await buildPayrollPdf(_sheet)));

  Future<void> _sendWhatsApp() {
    final sheet = _sheet;
    final total = sheet.fold(0.0, (sum, line) => sum + line.remaining);

    return sendPdfOnWhatsApp(
      context,
      message:
          'كشف مستحقات موقع ${SiteService.currentName} بتاريخ ${today()}\n'
          'الإجمالي: ${formatNumber(total)}',
      fileName: 'كشف المستحقات ${SiteService.currentName} ${today()}',
      pdf: () => buildPayrollPdf(sheet),
    );
  }

  Widget _table() {
    const bold = TextStyle(fontWeight: FontWeight.bold, fontSize: 18);
    final sheet = _sheet;
    final total = sheet.fold(0.0, (sum, line) => sum + line.remaining);
    final holds = holdsRetention(sheet);
    final held = sheet.fold(0.0, (sum, line) => sum + line.held);

    return Panel(
      child: SimpleTable(
        headers: [...payrollHeaders(sheet), 'التحكم'],
        columnLines: true,
        // The empty column to write in is the wide one.
        columnWidths: {holds ? 4 : 3: const FlexColumnWidth(1.6)},
        rows: [
          for (final line in sheet)
            [
              AccountLink(
                name: line.name,
                source: Source.fromLabel(line.source),
                onClosed: _load,
              ),
              Text(line.source),
              Text('${formatNumber(line.remaining)} ج.م'),
              if (holds)
                Text(line.held == 0 ? '' : '${formatNumber(line.held)} ج.م'),
              const SizedBox.shrink(),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: 'تعديل المبلغ في الكشف',
                    onPressed: () => _editAmount(line),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'حذف من الكشف',
                    onPressed: () => setState(() => _removed.add(_key(line))),
                  ),
                ],
              ),
            ],
        ],
        total: [
          const Text('الإجمالي الكلي', style: bold),
          const SizedBox.shrink(),
          Text(
            '${formatNumber(total)} ج.م',
            style: bold.copyWith(color: AppColors.goldLight),
          ),
          if (holds) Text('${formatNumber(held)} ج.م', style: bold),
          const SizedBox.shrink(),
          const SizedBox.shrink(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          PageHeader(
            title: 'كشف المستحقات',
            subtitle: 'العمال والموردين اللي ليهم فلوس',
            actions: [
              if (_amounts.isNotEmpty || _removed.isNotEmpty)
                OutlinedButton(
                  onPressed: () => setState(() {
                    _amounts.clear();
                    _removed.clear();
                  }),
                  child: const Text('رجّع الكشف زي ما كان'),
                ),
              ElevatedButton.icon(
                icon: const Icon(Icons.print),
                label: const Text('طباعة'),
                onPressed: _sheet.isEmpty ? null : _print,
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: const Text('إرسال واتساب'),
                onPressed: _sheet.isEmpty ? null : _sendWhatsApp,
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_lines.isEmpty)
            const Center(child: Text('مفيش حد ليه فلوس'))
          else
            _table(),
        ],
      ),
    );
  }
}
