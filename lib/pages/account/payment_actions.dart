import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/data_service.dart';
import '../../services/whatsapp_service.dart';
import '../../utils/format.dart';
import '../../utils/whatsapp_number.dart';
import '../../widgets/dialogs.dart';
import '../people/source.dart';
import 'pdf_common.dart';
import 'receipt_pdf.dart';

/// Prints the receipt of a payment or sends it on WhatsApp.
Future<void> handleReceipt(
  BuildContext context, {
  required String name,
  required Source source,
  required Map<String, Object?>? person,
  required Map<String, Object?> payment,
}) async {
  final choice = await showFormDialog(
    context,
    title: 'إيصال الدفعة',
    fields: const [
      FormFieldSpec.choice(
        'الإيصال',
        choices: {'print': 'طباعة', 'send': 'إرسال واتساب'},
        initial: 'print',
      ),
    ],
  );
  if (choice == null || !context.mounted) return;

  await guard(context, () async {
    final receipt = await buildReceipt(
      name: name,
      isIncome: source == Source.companies,
      payment: payment,
    );
    if (choice.first == 'print') return printPdf(receipt);

    final number = whatsAppNumber('${person?['phone'] ?? ''}');
    if (number == null) throw const DataError('سجل رقم موبايل صحيح الأول');

    await WhatsAppService.send(
      number: number,
      message:
          'إيصال بمبلغ ${formatNumber(payment['amount'] as num)} جنيه '
          'بتاريخ ${payment['date']}',
      fileName: 'إيصال ${payment['id']} $name',
      pdf: receipt,
    );
    if (context.mounted) {
      showMessage(context, 'في الشات اضغط Ctrl+V عشان ترفق الملف وابعت');
    }
  });
}

/// Shows the transfer picture of a payment, or lets the user attach one.
/// Returns true when a new picture was saved.
Future<bool> handleTransferPicture(BuildContext context, int paymentId) async {
  var saved = false;

  await guard(context, () async {
    final existing = await DataService.getAttachment(paymentId);
    if (!context.mounted) return;

    if (existing != null && !await _showPicture(context, existing)) return;

    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'صور', extensions: ['jpg', 'jpeg', 'png', 'webp']),
      ],
    );
    if (file == null) return;

    await DataService.saveAttachment(paymentId, await file.readAsBytes());
    saved = true;
  });

  return saved;
}

/// Returns true when the user asks to replace the picture.
Future<bool> _showPicture(BuildContext context, Uint8List image) async {
  final replace = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('صورة التحويل'),
      content: InteractiveViewer(child: Image.memory(image)),
      actions: [
        if (Session.can(Permission.editRecords))
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تغيير الصورة'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('إغلاق'),
        ),
      ],
    ),
  );
  return replace ?? false;
}
