import 'package:flutter/material.dart';

import '../../services/data_service.dart';
import '../../utils/payroll.dart';
import '../../widgets/dialogs.dart';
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
    guard(context, () async {
      final lines = buildPayroll(
        works: await DataService.getWorks(),
        openings: await DataService.getAccounts(),
        payments: await DataService.getPayments(),
        sources: [Source.workers.label, Source.suppliers.label],
      );
      if (mounted) setState(() => _lines = lines);
    });
  }

  Future<void> _print() =>
      guard(context, () async => printPdf(await buildPayrollPdf(_lines)));

  Widget _table() {
    final rows = payrollRows(_lines);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Table(
        border: TableBorder.all(color: Colors.white24),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {0: FlexColumnWidth(2.2), 3: FlexColumnWidth(2)},
        children: [
          _row(payrollHeaders, bold: true),
          for (var i = 0; i < rows.length; i++)
            _row(rows[i], bold: i == rows.length - 1),
        ],
      ),
    );
  }

  TableRow _row(List<String> cells, {required bool bold}) {
    return TableRow(
      children: [
        for (final cell in cells)
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              cell,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('كشف المستحقات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'طباعة',
            onPressed: _lines.isEmpty ? null : _print,
          ),
        ],
      ),
      body: _lines.isEmpty
          ? const Center(child: Text('مفيش حد ليه فلوس'))
          : _table(),
    );
  }
}
