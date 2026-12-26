import 'dart:convert';

/// One worker or supplier with their records, read from an import file.
class ImportedPerson {
  const ImportedPerson({
    required this.name,
    required this.source,
    required this.category,
    required this.openingBalance,
    required this.works,
    required this.payments,
    this.site,
  });

  final String name;
  final String source;
  final String category;
  final double openingBalance;

  /// The site all of this person's records belong to, if the file says.
  final String? site;

  /// Rows ready to be stored, without the name and source.
  final List<Map<String, Object?>> works;
  final List<Map<String, Object?>> payments;

  double get balance =>
      openingBalance + _sum(works, 'total') - _sum(payments, 'amount');

  static double _sum(List<Map<String, Object?>> rows, String key) =>
      rows.fold(0.0, (sum, row) => sum + (row[key] as double));
}

/// Reads an import file. Throws [FormatException] when anything in it is not
/// as expected, so that nothing gets imported partially.
List<ImportedPerson> parseImportFile(
  String content, {
  required Set<String> sources,
}) {
  final file = jsonDecode(content);
  if (file is! Map || file['format'] != 'eyad-import' || file['version'] != 1) {
    throw const FormatException('Not an import file');
  }

  String text(Object? value) {
    if (value is! String) throw const FormatException('Missing text');
    return value;
  }

  double number(Object? value) {
    if (value is! num || !value.isFinite) {
      throw const FormatException('Missing number');
    }
    return value.toDouble();
  }

  double positive(Object? value) {
    final result = number(value);
    if (result <= 0) throw const FormatException('Amounts must be positive');
    return result;
  }

  String date(Object? value) {
    final result = text(value);
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(result)) {
      throw const FormatException('Bad date');
    }
    return result;
  }

  List<Map<String, Object?>> rows(
    Object? value,
    Map<String, Object?> Function(Map<Object?, Object?> row) read,
  ) {
    if (value is! List) throw const FormatException('Missing list');
    return [for (final row in value) read(row as Map)];
  }

  final people = file['people'];
  if (people is! List) throw const FormatException('Missing people');

  return [
    for (final person in people.cast<Map<Object?, Object?>>())
      ImportedPerson(
        name: text(person['name']),
        source: sources.contains(person['source'])
            ? text(person['source'])
            : throw const FormatException('Unknown type'),
        category: text(person['category']),
        openingBalance: number(person['opening_balance']),
        site: person['site'] == null ? null : text(person['site']),
        works: rows(
          person['works'],
          (row) => {
            'date': date(row['date']),
            'description': text(row['description']),
            'qty': positive(row['qty']),
            'price': positive(row['price']),
            'total': positive(row['total']),
            'note': text(row['note']),
            // Only crew lines have these two.
            if (row['factor'] != null) 'factor': positive(row['factor']),
            if (row['admin_fee'] != null) 'admin_fee': number(row['admin_fee']),
            if (row['retention'] != null)
              'retention': positive(row['retention']),
          },
        ),
        payments: rows(
          person['payments'],
          (row) => {
            'date': date(row['date']),
            'amount': positive(row['amount']),
            'note': text(row['note']),
          },
        ),
      ),
  ];
}
