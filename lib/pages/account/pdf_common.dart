import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../services/site_service.dart';

/// Opens the print dialog for an already built document.
Future<void> printPdf(Uint8List bytes) async {
  await Printing.layoutPdf(onLayout: (format) async => bytes);
}

/// A document using the Arabic font.
Future<pw.Document> newDocument() async {
  final font = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Cairo-Regular.ttf'),
  );
  return pw.Document(
    theme: pw.ThemeData.withFont(base: font, bold: font),
  );
}

/// The company logo beside the document title.
Future<pw.Widget> documentHeader(String title) async {
  final logo = pw.MemoryImage(
    (await rootBundle.load('assets/logo.png')).buffer.asUint8List(),
  );

  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Image(logo, width: 80, height: 80),
      pw.Column(
        children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 26)),
          pw.Text('شركة إياد إنجنير للمقاولات والتوريدات'),
          pw.Text('موقع ${SiteService.currentName}'),
        ],
      ),
      pw.SizedBox(width: 80),
    ],
  );
}

/// A table that reads from right to left: the first header is the rightmost
/// column. The columns are reversed here because older versions of the pdf
/// package always lay them out from the left.
pw.Widget rtlTable(
  List<String> headers,
  List<List<String>> data, {
  List<double>? flex,
  double cellHeight = 0,
}) {
  return pw.TableHelper.fromTextArray(
    headers: headers.reversed.toList(),
    data: [for (final row in data) row.reversed.toList()],
    cellAlignment: pw.Alignment.center,
    cellHeight: cellHeight,
    headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey100),
    columnWidths: flex == null
        ? null
        : {
            for (final (index, width) in flex.reversed.indexed)
              index: pw.FlexColumnWidth(width),
          },
  );
}

pw.Widget signature(String title) => pw.Column(
  children: [
    pw.Text(title),
    pw.SizedBox(height: 35),
    pw.Text('................'),
  ],
);
