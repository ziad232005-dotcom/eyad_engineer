import 'package:flutter/material.dart';

import '../services/data_service.dart';
import '../utils/date_range.dart';
import '../utils/format.dart';
import '../utils/mason.dart';
import '../utils/monthly_totals.dart';
import '../utils/retention.dart';
import '../widgets/amount_card.dart';
import '../widgets/date_range_filter.dart';
import '../widgets/monthly_chart.dart';
import '../widgets/dialogs.dart';
import 'people/source.dart';

class FinancialSummaryPage extends StatefulWidget {
  const FinancialSummaryPage({super.key});

  @override
  State<FinancialSummaryPage> createState() => _FinancialSummaryPageState();
}

class _FinancialSummaryPageState extends State<FinancialSummaryPage> {
  List<Map<String, Object?>> _works = [];
  List<Map<String, Object?>> _payments = [];
  List<Map<String, Object?>> _expenses = [];
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    guard(context, () async {
      final works = await DataService.getWorks();
      final payments = await DataService.getPayments();
      final expenses = await DataService.getExpenses();
      if (mounted) {
        setState(() {
          _works = works;
          _payments = payments;
          _expenses = expenses;
        });
      }
    });
  }

  bool _inRange(Map<String, Object?> row) =>
      isInRange(row['date'], _range?.start, _range?.end);

  double _total(List<Map<String, Object?>> rows, String column, Source source) {
    return sumOf(
      rows.where((row) => row['source'] == source.label && _inRange(row)),
      column,
    );
  }

  Widget _section(Source source) {
    final deductions = sheetDeductions(
      _payments.where((row) => row['source'] == source.label && _inRange(row)),
    );
    final total = _total(_works, 'total', source) - deductions;
    final paid = _total(_payments, 'amount', source) - deductions;

    final held = heldRetention(
      _works.where((row) => row['source'] == source.label && _inRange(row)),
    );

    return Card(
      child: ListTile(
        title: Text(source.title, style: const TextStyle(fontSize: 20)),
        subtitle: Text(
          'الإجمالي: ${formatNumber(total)}\n'
          'المدفوع: ${formatNumber(paid)}\n'
          'المتبقي: ${formatNumber(total - paid - held)}'
          '${held == 0 ? '' : '\nضمان أعمال: ${formatNumber(held)}'}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = sumOf(_expenses.where(_inRange), 'amount');
    // Profit is the value of company work minus the cost of doing it.
    final profit =
        _total(_works, 'total', Source.companies) -
        _total(_works, 'total', Source.workers) -
        _total(_works, 'total', Source.suppliers) -
        expenses +
        sheetDeductions(_payments.where(_inRange));

    return Scaffold(
      appBar: AppBar(title: const Text('الملخص المالي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DateRangeFilter(
            range: _range,
            onChanged: (range) => setState(() => _range = range),
          ),
          MonthlyChart(
            months: monthlyTotals(
              payments: [
                for (final row in _payments)
                  if (!isSheetDeduction(row)) row,
              ],
              expenses: _expenses,
              companySource: Source.companies.label,
              now: DateTime.now(),
            ),
          ),
          for (final source in Source.values) _section(source),
          AmountCard('المصروفات العامة', expenses),
          AmountCard(
            'إجمالي الربح',
            profit,
            color: profit >= 0 ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }
}
