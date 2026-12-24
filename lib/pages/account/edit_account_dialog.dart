import 'package:flutter/material.dart';

import '../../services/data_service.dart';
import '../../utils/parse_number.dart';
import '../../utils/whatsapp_number.dart';
import '../../widgets/dialogs.dart';
import '../people/source.dart';

/// Edits contact, transfer, opening balance, due date and wage of one person.
/// Returns true when something was saved.
Future<bool> editAccount(
  BuildContext context,
  Source source,
  Map<String, Object?> person,
) async {
  final opening = (person['opening_balance'] as num).toDouble();
  final isWorker = source == Source.workers;
  final isCompany = source == Source.companies;

  final values = await showFormDialog(
    context,
    title: 'بيانات الحساب',
    fields: [
      FormFieldSpec('رقم الواتساب', initial: '${person['phone']}'),
      FormFieldSpec.choice(
        'طريقة التحويل',
        choices: const {
          '': 'غير محدد',
          'إنستاباي': 'إنستاباي',
          'محفظة إلكترونية': 'محفظة إلكترونية',
        },
        initial: '${person['transfer_method']}',
      ),
      FormFieldSpec(
        'رقم أو عنوان التحويل',
        initial: '${person['transfer_number']}',
      ),
      FormFieldSpec(
        'رصيد افتتاحي (اختياري)',
        initial: opening == 0 ? '' : '${opening.abs()}',
      ),
      FormFieldSpec.choice(
        'الرصيد الافتتاحي لمين',
        choices: {
          '1': isCompany ? 'ليك عند الشركة' : 'ليه عندك',
          '-1': isCompany ? 'الشركة دافعة مقدم' : 'سلفة عليه',
        },
        initial: opening < 0 ? '-1' : '1',
      ),
      FormFieldSpec.date(
        'ميعاد الدفع الجاي',
        initial: '${person['due_date']}',
        clearable: true,
      ),
      if (isWorker)
        FormFieldSpec(
          'اليومية',
          initial: person['daily_wage'] == 0 ? '' : '${person['daily_wage']}',
        ),
    ],
  );
  if (values == null) return false;

  /// An empty box means zero.
  double amount(String text) {
    if (text.trim().isEmpty) return 0;
    final value = parsePositiveNumber(text);
    if (value == null) throw const DataError('اكتب رقم صحيح');
    return value;
  }

  final phone = values[0].trim();
  if (phone.isNotEmpty && whatsAppNumber(phone) == null) {
    throw const DataError('رقم الموبايل مش صحيح');
  }

  await DataService.updateAccount(source.label, person['id'] as int, {
    'phone': phone,
    'transfer_method': values[1],
    'transfer_number': values[2].trim(),
    'opening_balance': amount(values[3]) * (values[4] == '-1' ? -1 : 1),
    'due_date': values[5],
    if (isWorker) 'daily_wage': amount(values[6]),
  });
  return true;
}
