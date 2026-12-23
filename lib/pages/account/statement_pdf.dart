import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../utils/format.dart';

/// Opens the print dialog for a statement built by [buildStatement].
Future<void> printStatement(Uint8List statement) async {
  await Printing.layoutPdf(onLayout: (format) async => statement);
}

/// The account statement of one worker, supplier or company as a PDF.
Future<Uint8List> buildStatement({
  required String name,
  required String source,
  required List<Map<String, Object?>> works,
  required List<Map<String, Object?>> payments,
  String transferDetails = '',
}) async {
  final font = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Cairo-Regular.ttf'),
  );
  final logo = pw.MemoryImage(
    (await rootBundle.load('assets/logo.png')).buffer.asUint8List(),
  );

  final total = sumOf(works, 'total');
  final paid = sumOf(payments, 'amount');

  pw.Widget table(List<String> headers, List<List<String>> data) =>
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: data,
        cellAlignment: pw.Alignment.center,
        headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey100),
      );

  pw.Widget signature(String title) => pw.Column(
    children: [
      pw.Text(title),
      pw.SizedBox(height: 35),
      pw.Text('................'),
    ],
  );

  final document = pw.Document(
    theme: pw.ThemeData.withFont(base: font, bold: font),
  );

  document.addPage(
    pw.MultiPage(
      textDirection: pw.TextDirection.rtl,
      build: (context) => [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Image(logo, width: 80, height: 80),
            pw.Column(
              children: [
                pw.Text('كشف حساب', style: const pw.TextStyle(fontSize: 26)),
                pw.Text('شركة إياد إنجنير للمقاولات والتوريدات'),
              ],
            ),
            pw.SizedBox(width: 80),
          ],
        ),
        pw.Divider(thickness: 2, color: PdfColors.amber700),
        pw.Text('الاسم : $name'),
        pw.Text('النوع : $source'),
        pw.Text('تاريخ الطباعة : ${today()}'),
        if (transferDetails.isNotEmpty) pw.Text('التحويل : $transferDetails'),
        pw.SizedBox(height: 20),
        table(
          ['التاريخ', 'البيان', 'الكمية', 'السعر', 'الإجمالي'],
          [
            for (final work in works)
              [
                '${work['date']}',
                '${work['description']}',
                formatNumber(work['qty'] as num),
                formatNumber(work['price'] as num),
                formatNumber(work['total'] as num),
              ],
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Text('سجل المدفوعات', style: const pw.TextStyle(fontSize: 18)),
        pw.SizedBox(height: 10),
        table(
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
        pw.Text('المتبقي : ${formatNumber(total - paid)}'),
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
