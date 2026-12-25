import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../utils/format.dart';
import '../../utils/payroll.dart';
import '../account/pdf_common.dart';

/// The payroll sheet, with a wide empty column to sign or write in.
Future<Uint8List> buildPayrollPdf(List<PayrollLine> lines) async {
  final header = await documentHeader('كشف المستحقات');
  final document = await newDocument();

  document.addPage(
    pw.MultiPage(
      textDirection: pw.TextDirection.rtl,
      build: (context) => [
        header,
        pw.Divider(thickness: 2, color: PdfColors.amber700),
        pw.Text('التاريخ : ${today()}'),
        pw.SizedBox(height: 12),
        rtlTable(
          payrollHeaders,
          payrollRows(lines),
          flex: const [2.2, 1.2, 1.5, 2],
          cellHeight: 28,
        ),
      ],
    ),
  );

  return document.save();
}
