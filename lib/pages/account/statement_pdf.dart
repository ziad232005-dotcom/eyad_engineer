import 'dart:math';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../utils/crew.dart';
import '../../utils/format.dart';
import '../../utils/mason.dart';
import '../../utils/retention.dart';
import 'pdf_common.dart';

/// The account statement of one worker, supplier or company as a PDF.
Future<Uint8List> buildStatement({
  required String name,
  required String source,
  required List<Map<String, Object?>> works,
  required List<Map<String, Object?>> payments,
  String transferDetails = '',
  double openingBalance = 0,
  bool crew = false,
  bool mason = false,
}) async {
  final deductions = sheetDeductions(payments);
  final total = sumOf(works, 'total') - deductions;
  final paid = sumOf(payments, 'amount') - deductions;
  final held = heldRetention(works);

  final header = await documentHeader('كشف حساب');
  final document = await newDocument();

  final worksTable = mason
      ? _masonWorks(works)
      : crew
      ? rtlTable(
          crewColumns.values.toList(),
          [
            for (final row in crewRows(works))
              [for (final column in crewColumns.keys) _cell(row[column])],
          ],
          flex: const [0.5, 1.4, 1.5, 1.3, 0.8, 0.9, 1.4, 2.4],
        )
      : rtlTable(
          [
            'التاريخ',
            'البيان',
            'الكمية',
            'السعر',
            'الإجمالي',
            if (held != 0) 'ضمان أعمال',
          ],
          [
            for (final work in works)
              [
                '${work['date']}',
                '${work['description']}',
                formatQuantity(work['qty'] as num),
                formatNumber(work['price'] as num),
                formatNumber(work['total'] as num),
                if (held != 0) formatNumber(work['retention'] as num),
              ],
          ],
        );
  final paymentsTable = mason
      ? rtlTable(
          masonPaymentColumns.values.toList(),
          [
            for (final row in masonPaymentRows(payments))
              [for (final key in masonPaymentColumns.keys) _cell(row[key])],
          ],
          flex: const [0.5, 1.3, 1.2, 1.6],
        )
      : rtlTable(
          ['التاريخ', 'الدفعة', 'الملاحظات'],
          [
            for (final payment in payments)
              [
                '${payment['date']}',
                formatNumber(payment['amount'] as num),
                '${payment['note']}',
              ],
          ],
          flex: const [1.3, 1.2, 2],
        );

  const rowHeight = 21.0;
  const restHeight = 320.0;

  // The work on the right and the payments beside it, as in the sheets.
  document.addPage(
    onePage(
      minWidth: crew || mason ? 820 : 640,
      height: restHeight + max(works.length, payments.length) * rowHeight,
      children: [
        header,
        pw.Divider(thickness: 2, color: PdfColors.amber700),
        pw.Text('الاسم : $name'),
        pw.Text('النوع : $source'),
        pw.Text('تاريخ الطباعة : ${today()}'),
        if (transferDetails.isNotEmpty) pw.Text('التحويل : $transferDetails'),
        pw.SizedBox(height: 12),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(flex: crew ? 7 : 3, child: worksTable),
            pw.SizedBox(width: 10),
            pw.Expanded(flex: crew ? 3 : 2, child: paymentsTable),
          ],
        ),
        pw.SizedBox(height: 12),
        if (crew)
          pw.Text('إجمالي الدقات بالألف : ${formatQuantity(crewShots(works))}'),
        pw.Text(
          '${mason ? 'المستحق' : 'إجمالي الأعمال'} : ${formatNumber(total)}',
        ),
        pw.Text(
          '${mason ? 'المدفوع' : 'إجمالي المدفوع'} : ${formatNumber(paid)}',
        ),
        if (openingBalance != 0)
          pw.Text('رصيد افتتاحي : ${formatNumber(openingBalance)}'),
        pw.Row(
          children: [
            pw.Text(
              '${mason ? 'الرصيد المتبقي' : 'المتبقي'} : '
              '${formatNumber(openingBalance + total - paid - held)}',
            ),
            if (held != 0 || mason) ...[
              pw.SizedBox(width: 40),
              pw.Text('ضمان أعمال : ${formatNumber(held)}'),
            ],
          ],
        ),
        pw.SizedBox(height: 24),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            signature('المحاسب الأول'),
            signature('المحاسب الثاني'),
            signature('المدير'),
          ],
        ),
      ],
    ),
  );

  return document.save();
}

pw.Widget _masonWorks(List<Map<String, Object?>> works) {
  final rows = masonWorkRows(works);
  // Some of the sheets have no date column for the work.
  final columns = {...masonWorkColumns};
  if (rows.every((row) => row['date'] == '')) columns.remove('date');

  return rtlTable(
    columns.values.toList(),
    [
      for (final row in rows) [for (final key in columns.keys) _cell(row[key])],
    ],
    flex: [
      for (final key in columns.keys)
        switch (key) {
          'description' => 1.6,
          'note' => 2,
          'qty' => 0.7,
          _ => 1.1,
        },
    ],
  );
}

String _cell(Object? value) =>
    value is num ? formatQuantity(value) : '${value ?? ''}';
