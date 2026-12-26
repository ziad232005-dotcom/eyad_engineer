import 'format.dart';
import 'retention.dart';

/// The category whose statements are laid out as the company's own sheets for
/// the builders: what the sheet leaves empty stays empty.
const masonCategory = 'البنّاء';

/// Column key mapped to its heading, in the order of the sheet.
const masonWorkColumns = {
  'date': 'التاريخ',
  'description': 'البيان',
  'qty': 'الكمية',
  'price': 'السعر',
  'total': 'الإجمالي',
  'retention': 'ضمان أعمال',
  'note': 'ملاحظات',
};

const masonPaymentColumns = {
  'serial': 'م',
  'date': 'التاريخ',
  'amount': 'المبلغ',
  'note': 'ملاحظات',
};

/// Whether the row has [cell] filled in only to be storable, being empty in
/// the sheet it came from.
bool isBlank(Map<String, Object?> row, String cell) =>
    '${row['blank'] ?? ''}'.split(',').contains(cell);

/// An amount a sheet takes off the work itself, so it is not money paid.
bool isSheetDeduction(Map<String, Object?> payment) {
  final note = '${payment['note']}';
  return note.startsWith('خصم ') && note.endsWith('في الشيت');
}

double sheetDeductions(Iterable<Map<String, Object?>> payments) =>
    sumOf(payments.where(isSheetDeduction), 'amount');

List<Map<String, Object?>> masonWorkRows(List<Map<String, Object?>> works) => [
  for (final work in works)
    {
      ...work,
      for (final cell in const ['date', 'qty', 'price'])
        if (isBlank(work, cell)) cell: '',
      if (heldRetention([work]) == 0) 'retention': '',
    },
];

/// The payments as the sheet lists them, without its deductions.
List<Map<String, Object?>> masonPaymentRows(
  List<Map<String, Object?>> payments,
) => [
  for (final (index, payment)
      in payments.where((p) => !isSheetDeduction(p)).indexed)
    {...payment, 'serial': index + 1, if (isBlank(payment, 'date')) 'date': ''},
];
