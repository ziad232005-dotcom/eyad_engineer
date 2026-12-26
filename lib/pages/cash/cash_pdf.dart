import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../utils/format.dart';
import '../account/pdf_common.dart';

/// Above this, one page would be too small to read.
const _rowsOnOnePage = 80;

/// The entries of the cash box with their totals.
Future<Uint8List> buildCashPdf(
  List<Map<String, Object?>> entries, {
  required double income,
  required double expenses,
}) async {
  final header = await documentHeader('كشف الخزنة');
  final document = await newDocument();

  final children = [
    header,
    pw.Divider(thickness: 2, color: PdfColors.amber700),
    pw.Text('تاريخ الطباعة : ${today()}'),
    pw.Text('المقبوضات : ${formatNumber(income)}'),
    pw.Text('المصروفات : ${formatNumber(expenses)}'),
    pw.Text('الرصيد : ${formatNumber(income - expenses)}'),
    pw.SizedBox(height: 12),
    rtlTable(
      ['التاريخ', 'المصدر', 'الاسم', 'المبلغ', 'ملاحظات'],
      [
        for (final entry in entries)
          [
            '${entry['date']}',
            '${entry['source']}',
            '${entry['name']}',
            formatNumber(entry['amount'] as num),
            '${entry['note']}',
          ],
      ],
      flex: const [1.2, 0.9, 1.7, 1.2, 2],
    ),
  ];

  document.addPage(
    entries.length <= _rowsOnOnePage
        ? onePage(
            minWidth: 640,
            height: 260 + entries.length * 21,
            children: children,
          )
        : pw.MultiPage(
            margin: const pw.EdgeInsets.all(24),
            textDirection: pw.TextDirection.rtl,
            build: (context) => children,
          ),
  );

  return document.save();
}
