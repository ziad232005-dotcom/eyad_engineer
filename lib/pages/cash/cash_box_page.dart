import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../utils/format.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/records_table.dart';
import '../people/source.dart';

/// Money received from companies and paid to workers and suppliers.
class CashBoxPage extends StatefulWidget {
  const CashBoxPage({super.key});

  @override
  State<CashBoxPage> createState() => _CashBoxPageState();
}

class _CashBoxPageState extends State<CashBoxPage> {
  List<Map<String, Object?>> _entries = [];
  String? _filter;

  @override
  void initState() {
    super.initState();
    guard(context, () async {
      final entries = await ApiService.getCash();
      if (mounted) setState(() => _entries = entries);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = _entries
        .where((entry) => _filter == null || entry['source'] == _filter)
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
      appBar: AppBar(title: const Text('الخزنة')),
      body: Column(
        children: [
          Wrap(
            spacing: 10,
            children: [
              for (final source in [
                null,
                for (final source in Source.values) source.label,
                ApiService.expensesLabel,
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
