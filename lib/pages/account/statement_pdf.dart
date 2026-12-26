import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../utils/crew.dart';
import '../../utils/format.dart';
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
}) async {
  final total = sumOf(works, 'total');
  final paid = sumOf(payments, 'amount');
  final held = heldRetention(works);

  final header = await documentHeader('كشف حساب');
  final document = await newDocument();

  document.addPage(
    pw.MultiPage(
      // The crew's sheet has too many columns for an upright page.
      pageFormat: crew ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
      textDirection: pw.TextDirection.rtl,
      build: (context) => [
        header,
        pw.Divider(thickness: 2, color: PdfColors.amber700),
        pw.Text('الاسم : $name'),
        pw.Text('النوع : $source'),
        pw.Text('تاريخ الطباعة : ${today()}'),
        if (transferDetails.isNotEmpty) pw.Text('التحويل : $transferDetails'),
        pw.SizedBox(height: 20),
        if (crew) ...[
          rtlTable(
            crewColumns.values.toList(),
            [
              for (final row in crewRows(works))
                [for (final column in crewColumns.keys) _cell(row[column])],
            ],
            flex: const [0.5, 1.4, 1.5, 1.3, 0.8, 0.9, 1.4, 2.4],
            fontSize: 10,
          ),
          pw.SizedBox(height: 8),
          pw.Text('إجمالي الدقات بالألف : ${formatQuantity(crewShots(works))}'),
        ] else
          rtlTable(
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
          ),
        pw.SizedBox(height: 20),
        pw.Text('سجل المدفوعات', style: const pw.TextStyle(fontSize: 18)),
        pw.SizedBox(height: 10),
        rtlTable(
          ['التاريخ', 'الدفعة', 'الملاحظات'],
          [
            for (final payment in payments)
              [
                '${payment['date']}',
                formatNumber(payment['amount'] as num),
                '${payment['note']}',
              ],
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Text('إجمالي الأعمال : ${formatNumber(total)}'),
        pw.Text('إجمالي المدفوع : ${formatNumber(paid)}'),
        if (openingBalance != 0)
          pw.Text('رصيد افتتاحي : ${formatNumber(openingBalance)}'),
        if (held != 0) pw.Text('ضمان أعمال محجوز : ${formatNumber(held)}'),
        pw.Text(
          'المتبقي : ${formatNumber(openingBalance + total - paid - held)}',
        ),
        pw.SizedBox(height: 50),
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

String _cell(Object? value) =>
    value is num ? formatQuantity(value) : '${value ?? ''}';
