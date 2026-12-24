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
        pw.TableHelper.fromTextArray(
          headers: payrollHeaders,
          data: payrollRows(lines),
          tableDirection: pw.TextDirection.rtl,
          cellAlignment: pw.Alignment.center,
          cellHeight: 28,
          headerDecoration: const pw.BoxDecoration(
            color: PdfColors.blueGrey100,
          ),
          // Right-to-left tables count columns from the left.
          columnWidths: const {
            0: pw.FlexColumnWidth(2),
            1: pw.FlexColumnWidth(1.5),
            2: pw.FlexColumnWidth(1.2),
            3: pw.FlexColumnWidth(2.2),
          },
        ),
      ],
    ),
  );

  return document.save();
}
