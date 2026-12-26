import 'package:flutter/material.dart';

import '../../services/data_service.dart';
import '../../services/site_service.dart';
import '../../utils/date_range.dart';
import '../../utils/format.dart';
import '../../widgets/date_range_filter.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/records_table.dart';
import '../account/send_pdf.dart';
import '../people/source.dart';
import 'cash_pdf.dart';

/// Money received from companies and paid to workers and suppliers.
class CashBoxPage extends StatefulWidget {
  const CashBoxPage({super.key});

  @override
  State<CashBoxPage> createState() => _CashBoxPageState();
}

class _CashBoxPageState extends State<CashBoxPage> {
  List<Map<String, Object?>> _entries = [];
  String? _filter;
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    guard(context, () async {
      final entries = await DataService.getCash();
      if (mounted) setState(() => _entries = entries);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = _entries
        .where(
          (entry) =>
              (_filter == null || entry['source'] == _filter) &&
              isInRange(entry['date'], _range?.start, _range?.end),
        )
        .toList();
    bool isIncome(Map<String, Object?> entry) =>
        entry['source'] == Source.companies.label;

    final income = sumOf(visible.where(isIncome), 'amount');
    final expenses = sumOf(visible.where((e) => !isIncome(e)), 'amount');

    Widget box(String title, double value, Color color) => Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title),
            Text(
              formatNumber(value),
              style: TextStyle(color: color, fontSize: 18),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('الخزنة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.send),
            tooltip: 'إرسال واتساب',
            onPressed: visible.isEmpty
                ? null
                : () => sendPdfOnWhatsApp(
                    context,
                    message:
                        'كشف خزنة موقع ${SiteService.currentName} '
                        'بتاريخ ${today()}\n'
                        'الرصيد: ${formatNumber(income - expenses)}',
                    fileName:
                        'كشف الخزنة ${SiteService.currentName} ${today()}',
                    pdf: () => buildCashPdf(
                      visible,
                      income: income,
                      expenses: expenses,
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          DateRangeFilter(
            range: _range,
            onChanged: (range) => setState(() => _range = range),
          ),
          Wrap(
            spacing: 10,
            children: [
              for (final source in [
                null,
                for (final source in Source.values) source.label,
                DataService.expensesLabel,
              ])
                FilterChip(
                  label: Text(source ?? 'الكل'),
                  selected: _filter == source,
                  onSelected: (_) => setState(() => _filter = source),
                ),
            ],
          ),
          Wrap(
            spacing: 10,
            children: [
              box('المقبوضات', income, Colors.green),
              box('المصروفات', expenses, Colors.red),
              box('الرصيد', income - expenses, Colors.amber),
            ],
          ),
          Expanded(
            child: RecordsTable(
              columns: const {
                'date': 'التاريخ',
                'source': 'المصدر',
                'name': 'الاسم',
                'amount': 'المبلغ',
                'note': 'ملاحظات',
              },
              rows: visible,
            ),
          ),
        ],
      ),
    );
  }
}
