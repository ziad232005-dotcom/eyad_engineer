import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../utils/format.dart';
import 'pdf_common.dart';

/// Proof of one payment. [isIncome] is true when the money came to us.
Future<Uint8List> buildReceipt({
  required String name,
  required bool isIncome,
  required Map<String, Object?> payment,
}) async {
  final header = await documentHeader('إيصال');
  final document = await newDocument();
  final note = '${payment['note'] ?? ''}';

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a5,
      textDirection: pw.TextDirection.rtl,
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          header,
          pw.Divider(thickness: 2, color: PdfColors.amber700),
          pw.Text('رقم الإيصال : ${payment['id']}'),
          pw.Text('التاريخ : ${payment['date']}'),
          pw.Text('${isIncome ? 'استلمنا من' : 'صرفنا إلى'} : $name'),
          pw.Text(
            'مبلغ : ${formatNumber(payment['amount'] as num)} جنيه',
            style: const pw.TextStyle(fontSize: 18),
          ),
          if (note.isNotEmpty) pw.Text('وذلك عن : $note'),
          pw.Spacer(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [signature('المستلم'), signature('الحسابات')],
          ),
        ],
      ),
    ),
  );

  return document.save();
}
