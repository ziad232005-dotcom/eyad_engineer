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
    onePage(
      minWidth: 540,
      height: 220 + (lines.length + 2) * 30,
      children: [
        header,
        pw.Divider(thickness: 2, color: PdfColors.amber700),
        pw.Text('التاريخ : ${today()}'),
        pw.SizedBox(height: 12),
        rtlTable(
          payrollHeaders(lines),
          payrollRows(lines),
          flex: [2.2, 1.2, 1.5, if (holdsRetention(lines)) 1.5, 2],
          cellHeight: 28,
        ),
      ],
    ),
  );

  return document.save();
}
