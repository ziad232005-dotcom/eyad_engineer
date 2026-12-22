import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../utils/format.dart';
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
      final works = await ApiService.getWorks();
      final payments = await ApiService.getPayments();
      final expenses = await ApiService.getExpenses();
      if (mounted) {
        setState(() {
          _works = works;
          _payments = payments;
          _expenses = expenses;
        });
      }
    });
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _range,
    );
    if (picked != null && mounted) setState(() => _range = picked);
  }

  bool _inRange(Map<String, Object?> row) {
    if (_range == null) return true;

    final date = DateTime.parse(row['date'] as String);
    return !date.isBefore(_range!.start) && !date.isAfter(_range!.end);
  }

  double _total(
    List<Map<String, Object?>> rows,
    String column,
    Source source,
  ) {
    return sumOf(
      rows.where((row) => row['source'] == source.label && _inRange(row)),
      column,
    );
  }

  Widget _section(Source source) {
    final total = _total(_works, 'total', source);
    final paid = _total(_payments, 'amount', source);

    return Card(
      child: ListTile(
        title: Text(source.title, style: const TextStyle(fontSize: 20)),
        subtitle: Text(
          'الإجمالي: ${formatNumber(total)}\n'
          'المدفوع: ${formatNumber(paid)}\n'
          'المتبقي: ${formatNumber(total - paid)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = sumOf(_expenses.where(_inRange), 'amount');
    // Profit is the value of company work minus the cost of doing it.
    final profit = _total(_works, 'total', Source.companies) -
        _total(_works, 'total', Source.workers) -
        _total(_works, 'total', Source.suppliers) -
        expenses;
    String day(DateTime date) => '${date.day}/${date.month}/${date.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('الملخص المالي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton.icon(
            onPressed: _pickRange,
            icon: const Icon(Icons.date_range),
            label: Text(
              _range == null
                  ? 'اختر الفترة'
                  : '${day(_range!.start)} - ${day(_range!.end)}',
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _range = null),
            child: const Text('عرض كل البيانات'),
          ),
          for (final source in Source.values) _section(source),
          Card(
            child: ListTile(
              title: const Text('المصروفات العامة'),
              trailing: Text(formatNumber(expenses)),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('إجمالي الربح'),
              trailing: Text(
                formatNumber(profit),
                style: TextStyle(
                  color: profit >= 0 ? Colors.green : Colors.red,
                  fontSize: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
