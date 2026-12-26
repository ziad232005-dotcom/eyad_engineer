import 'package:flutter/material.dart';

import '../../services/data_service.dart';
import '../../services/site_service.dart';
import '../../services/whatsapp_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/format.dart';
import '../../utils/payroll.dart';
import '../../utils/whatsapp_number.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/page_header.dart';
import '../../widgets/panel.dart';
import '../../widgets/simple_table.dart';
import '../account/account_link.dart';
import '../account/pdf_common.dart';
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

  Future<void> _print() =>
      guard(context, () async => printPdf(await buildPayrollPdf(_lines)));

  Future<void> _sendWhatsApp() async {
    final values = await showFormPage(
      context,
      title: 'إرسال الكشف واتساب',
      fields: const [FormFieldSpec('رقم الموبايل')],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final number = whatsAppNumber(values.first);
      if (number == null) throw const DataError('اكتب رقم موبايل صحيح');

      final total = _lines.fold(0.0, (sum, line) => sum + line.remaining);
      await WhatsAppService.send(
        number: number,
        message:
            'كشف مستحقات موقع ${SiteService.currentName} بتاريخ ${today()}\n'
            'الإجمالي: ${formatNumber(total)}',
        fileName: 'كشف المستحقات ${SiteService.currentName} ${today()}',
        pdf: await buildPayrollPdf(_lines),
      );
      if (mounted) {
        showMessage(context, 'في الشات اضغط Ctrl+V عشان ترفق الملف وابعت');
      }
    });
  }

  Widget _table() {
    const bold = TextStyle(fontWeight: FontWeight.bold, fontSize: 18);
    final total = _lines.fold(0.0, (sum, line) => sum + line.remaining);

    return Panel(
      child: SimpleTable(
        headers: payrollHeaders,
        columnLines: true,
        columnWidths: const {3: FlexColumnWidth(1.6)},
        rows: [
          for (final line in _lines)
            [
              AccountLink(
                name: line.name,
                source: Source.fromLabel(line.source),
                onClosed: _load,
              ),
              Text(line.source),
              Text('${formatNumber(line.remaining)} ج.م'),
              const SizedBox.shrink(),
            ],
        ],
        total: [
          const Text('الإجمالي الكلي', style: bold),
          const SizedBox.shrink(),
          Text(
            '${formatNumber(total)} ج.م',
            style: bold.copyWith(color: AppColors.goldLight),
          ),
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
              ElevatedButton.icon(
                icon: const Icon(Icons.print),
                label: const Text('طباعة'),
                onPressed: _lines.isEmpty ? null : _print,
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: const Text('إرسال واتساب'),
                onPressed: _lines.isEmpty ? null : _sendWhatsApp,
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
