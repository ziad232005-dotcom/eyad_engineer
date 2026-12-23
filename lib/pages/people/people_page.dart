import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/data_service.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/search_field.dart';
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
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
        final all = await switch (widget.source) {
          Source.workers => DataService.getWorkers(),
          Source.suppliers => DataService.getSuppliers(),
          Source.companies => DataService.getCompanies(),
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
        Source.workers => DataService.addWorker(data),
        Source.suppliers => DataService.addSupplier(data),
        Source.companies => DataService.addCompany(data),
      };
      await _load();
    });
  }

  Future<void> _rename(Map<String, Object?> person) async {
    final values = await showFormDialog(
      context,
      title: 'تعديل الاسم',
      fields: [FormFieldSpec('الاسم', initial: person['name'] as String)],
    );
    final name = values?.first.trim() ?? '';
    if (name.isEmpty || !mounted) return;

    await guard(context, () async {
      await DataService.renamePerson(
        widget.source.label,
        person['id'] as int,
        name,
      );
      await _load();
    });
  }

  Future<void> _delete(int id) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await switch (widget.source) {
        Source.workers => DataService.deleteWorker(id),
        Source.suppliers => DataService.deleteSupplier(id),
        Source.companies => DataService.deleteCompany(id),
      };
      await _load();
    });
  }

  Widget _tile(Map<String, Object?> person) {
    final name = person['name'] as String;

    return Card(
      child: ListTile(
        title: Text(name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (Session.can(Permission.editRecords))
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _rename(person),
              ),
            if (Session.can(Permission.deleteRecords))
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _delete(person['id'] as int),
              ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AccountPage(name: name, source: widget.source),
          ),
        ),
      ),
    );
  }

  Widget _list() {
    final query = _search.toLowerCase();
    final visible = _people
        .where((p) => (p['name'] as String).toLowerCase().contains(query))
        .toList();

    if (visible.isEmpty) {
      return const Center(child: Text('مفيش أسماء'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [for (final person in visible) _tile(person)],
    );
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
      body: Column(
        children: [
          SearchField(
            onChanged: (value) => setState(() => _search = value.trim()),
          ),
          Expanded(child: _list()),
        ],
      ),
    );
  }
}
