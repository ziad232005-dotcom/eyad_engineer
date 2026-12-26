import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../services/import_service.dart';
import '../../utils/format.dart';
import '../../utils/import_data.dart';
import '../../widgets/dialogs.dart';

/// Lets the user pick an import file, shows what is in it and adds it.
Future<void> importFromFile(BuildContext context) => guard(context, () async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(label: 'ملف استيراد', extensions: ['json']),
    ],
  );
  if (file == null) return;

  final List<ImportedPerson> people;
  try {
    people = parseImportFile(
      await file.readAsString(),
      sources: ImportService.sources,
    );
  } on FormatException {
    if (context.mounted) showMessage(context, 'الملف ده مش ملف استيراد سليم');
    return;
  }

  final existing = await ImportService.existingNames(people);
  if (!context.mounted || !await _confirm(context, people, existing)) return;

  final added = await ImportService.importPeople(people);
  if (context.mounted) showMessage(context, 'اتضاف $added اسم');
});

Future<bool> _confirm(
  BuildContext context,
  List<ImportedPerson> people,
  List<String> existing,
) async {
  final fresh = people.where((person) => !existing.contains(person.name));

  final hasSite = people.any((person) => person.site != null);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('راجع قبل الاستيراد'),
      content: SizedBox(
        width: 420,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final person in people)
              ListTile(
                dense: true,
                title: Text('${person.name} (${person.source})'),
                subtitle: Text(
                  existing.contains(person.name)
                      ? 'موجود بالفعل، مش هيتضاف تاني'
                      : 'شغل: ${person.works.length}  |  '
                            'دفعات: ${person.payments.length}'
                            '${person.site == null ? '' : '  |  ${person.site}'}',
                ),
                trailing: Text(formatNumber(person.balance)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: fresh.isEmpty && !hasSite
              ? null
              : () => Navigator.pop(context, true),
          child: const Text('استيراد'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
