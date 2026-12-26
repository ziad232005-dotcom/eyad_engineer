import 'dart:math';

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
/// column, and [flex] gives the column widths in the same order.
pw.Widget rtlTable(
  List<String> headers,
  List<List<String>> data, {
  List<double>? flex,
  double cellHeight = 0,
}) {
  const style = pw.TextStyle(fontSize: 10);

  return pw.TableHelper.fromTextArray(
    headers: headers,
    data: data,
    tableDirection: pw.TextDirection.rtl,
    cellAlignment: pw.Alignment.center,
    cellHeight: cellHeight,
    cellPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 1),
    cellStyle: style,
    headerStyle: style,
    headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey100),
    // The library counts column widths from the left.
    columnWidths: flex == null
        ? null
        : {
            for (final (index, width) in flex.reversed.indexed)
              index: pw.FlexColumnWidth(width),
          },
  );
}

/// A single A4 page holding [children], shrunk as much as needed. They are
/// laid out at least [minWidth] wide and about [height] tall; the page is
/// turned whichever way leaves them larger.
pw.Page onePage({
  required double minWidth,
  required double height,
  required List<pw.Widget> children,
}) {
  const margin = 24.0;
  double scale(PdfPageFormat page) => min(
    (page.width - 2 * margin) / minWidth,
    (page.height - 2 * margin) / height,
  );

  const upright = PdfPageFormat.a4;
  final format = scale(upright) >= scale(upright.landscape)
      ? upright
      : upright.landscape;
  final available = format.width - 2 * margin;
  // Tall content is laid out wider, so that it still fills the page once
  // shrunk.
  // Short content is laid out as wide as the page, to stay centred on it.
  final width = [
    minWidth,
    available,
    height * available / (format.height - 2 * margin),
  ].reduce(max);

  return pw.Page(
    pageFormat: format,
    margin: const pw.EdgeInsets.all(margin),
    textDirection: pw.TextDirection.rtl,
    build: (context) => pw.Align(
      alignment: pw.Alignment.topCenter,
      child: pw.FittedBox(
        fit: pw.BoxFit.scaleDown,
        child: pw.SizedBox(
          width: width,
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

pw.Widget signature(String title) => pw.Column(
  children: [
    pw.Text(title),
    pw.SizedBox(height: 35),
    pw.Text('................'),
  ],
);
