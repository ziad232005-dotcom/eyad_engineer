import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/api_service.dart';
import '../../widgets/dialogs.dart';
import '../account/account_page.dart';
import 'source.dart';

/// Workers or suppliers of one section, or all companies.
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key, required this.source, this.category});

  final Source source;
  final String? category;

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  List<Map<String, Object?>> _people = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
        final all = await switch (widget.source) {
          Source.workers => ApiService.getWorkers(),
          Source.suppliers => ApiService.getSuppliers(),
          Source.companies => ApiService.getCompanies(),
        };
        final people = all
            .where((person) =>
                widget.category == null ||
                person['category'] == widget.category)
            .toList();
        if (mounted) setState(() => _people = people);
      });

  Future<void> _add() async {
    final values = await showFormDialog(
      context,
      title: 'إضافة',
      fields: const [FormFieldSpec('الاسم')],
    );
    final name = values?.first.trim() ?? '';
    if (name.isEmpty || !mounted) return;

    await guard(context, () async {
      final data = {
        'name': name,
        if (widget.category != null) 'category': widget.category,
      };
      await switch (widget.source) {
        Source.workers => ApiService.addWorker(data),
        Source.suppliers => ApiService.addSupplier(data),
        Source.companies => ApiService.addCompany(data),
      };
      await _load();
    });
  }

  Future<void> _delete(int id) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await switch (widget.source) {
        Source.workers => ApiService.deleteWorker(id),
        Source.suppliers => ApiService.deleteSupplier(id),
        Source.companies => ApiService.deleteCompany(id),
      };
      await _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category ?? widget.source.title),
        actions: [
          if (Session.can(Permission.manageLists))
            IconButton(icon: const Icon(Icons.add), onPressed: _add),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final person in _people)
            Card(
              child: ListTile(
                title: Text(person['name'] as String),
                trailing: Session.can(Permission.deleteRecords)
                    ? IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _delete(person['id'] as int),
                      )
                    : null,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AccountPage(
                      name: person['name'] as String,
                      source: widget.source,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
