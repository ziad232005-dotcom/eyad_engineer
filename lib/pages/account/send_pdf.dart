import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../services/data_service.dart';
import '../../services/whatsapp_service.dart';
import '../../utils/whatsapp_number.dart';
import '../../widgets/dialogs.dart';

/// Asks for a mobile number and prepares [pdf] to be sent to it on WhatsApp.
Future<void> sendPdfOnWhatsApp(
  BuildContext context, {
  required String message,
  required String fileName,
  required Future<Uint8List> Function() pdf,
}) async {
  final values = await showFormPage(
    context,
    title: 'إرسال الكشف واتساب',
    fields: const [FormFieldSpec('رقم الموبايل')],
  );
  if (values == null || !context.mounted) return;

  await guard(context, () async {
    final number = whatsAppNumber(values.first);
    if (number == null) throw const DataError('اكتب رقم موبايل صحيح');

    await WhatsAppService.send(
      number: number,
      message: message,
      fileName: fileName,
      pdf: await pdf(),
    );
    if (context.mounted) {
      showMessage(context, 'في الشات اضغط Ctrl+V عشان ترفق الملف وابعت');
    }
  });
}
