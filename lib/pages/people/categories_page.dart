import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/data_service.dart';
import '../../widgets/dialogs.dart';
import 'people_page.dart';
import 'source.dart';

/// Sections of workers or suppliers.
class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, required this.source});

  final Source source;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
        final categories =
            await DataService.getCategories(widget.source.label);
        if (mounted) setState(() => _categories = categories);
      });

  Future<void> _add() async {
    final values = await showFormDialog(
      context,
      title: 'إضافة قسم',
      fields: const [FormFieldSpec('اسم القسم')],
    );
    final name = values?.first.trim() ?? '';
    if (name.isEmpty || !mounted) return;

    await guard(context, () async {
      await DataService.addCategory(widget.source.label, name);
      await _load();
    });
  }

  Future<void> _delete(String name) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await DataService.deleteCategory(widget.source.label, name);
      await _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.source.title),
        actions: [
          if (Session.can(Permission.manageLists))
            IconButton(icon: const Icon(Icons.add), onPressed: _add),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final category in _categories)
            Card(
              child: ListTile(
                title: Text(category),
                trailing: Session.can(Permission.deleteRecords)
                    ? IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _delete(category),
                      )
                    : null,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PeoplePage(
                      source: widget.source,
                      category: category,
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
