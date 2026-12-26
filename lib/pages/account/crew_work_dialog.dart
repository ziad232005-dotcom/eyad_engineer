import 'package:flutter/material.dart';

import '../../services/data_service.dart';
import '../../utils/crew.dart';
import '../../utils/format.dart';
import '../../utils/parse_number.dart';
import '../../widgets/dialogs.dart';

/// Asks for one crew line, filled like a row of the crew's sheet. Returns the
/// columns to store, or null if cancelled.
Future<Map<String, Object?>?> showCrewWorkDialog(
  BuildContext context, {
  Map<String, Object?>? existing,
}) async {
  final values = await showFormPage(
    context,
    title: existing == null ? 'إضافة دقات' : 'تعديل دقات',
    fields: [
      FormFieldSpec.date('التاريخ', initial: '${existing?['date'] ?? today()}'),
      FormFieldSpec('عدد الدقات بالألف', initial: '${existing?['qty'] ?? ''}'),
      FormFieldSpec(
        'البيان',
        initial: '${existing?['factor'] ?? crewDefaultFactor}',
      ),
      FormFieldSpec('السعر', initial: '${existing?['price'] ?? ''}'),
      FormFieldSpec('الإدارة', initial: '${existing?['admin_fee'] ?? ''}'),
      FormFieldSpec('ملاحظات', initial: '${existing?['note'] ?? ''}'),
    ],
  );
  if (values == null) return null;

  final shots = parsePositiveNumber(values[1]);
  final factor = parsePositiveNumber(values[2]);
  final price = parsePositiveNumber(values[3]);
  final noAdminFee = ['', '0', '0.0'].contains(values[4].trim());
  final adminFee = noAdminFee ? 0.0 : parsePositiveNumber(values[4]);
  if (shots == null || factor == null || price == null || adminFee == null) {
    throw const DataError('اكتب أرقام صحيحة');
  }

  return {
    'date': values[0],
    'desc': 'دقات',
    'qty': shots,
    'factor': factor,
    'price': price,
    'admin_fee': adminFee,
    'note': values[5],
  };
}
