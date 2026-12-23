import 'package:flutter/material.dart';

import '../security/permissions.dart';
import '../services/data_service.dart';
import '../utils/format.dart';
import '../widgets/dialogs.dart';
import 'people/source.dart';

/// Profit or loss of every project.
class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  List<Map<String, Object?>> _projects = [];
  List<Map<String, Object?>> _works = [];
  List<Map<String, Object?>> _payments = [];
  List<Map<String, Object?>> _expenses = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
        final projects = await DataService.getProjects();
        final works = await DataService.getWorks();
        final payments = await DataService.getPayments();
        final expenses = await DataService.getExpenses();
        if (mounted) {
          setState(() {
            _projects = projects;
            _works = works;
            _payments = payments;
            _expenses = expenses;
          });
        }
      });

  Future<void> _add() async {
    final values = await showFormDialog(
      context,
      title: 'مشروع جديد',
      fields: const [FormFieldSpec('اسم المشروع')],
    );
    final name = values?.first.trim() ?? '';
    if (name.isEmpty || !mounted) return;

    await guard(context, () async {
      await DataService.addProject(name);
      await _load();
    });
  }

  Future<void> _rename(Map<String, Object?> project) async {
    final values = await showFormDialog(
      context,
      title: 'تعديل اسم المشروع',
      fields: [FormFieldSpec('الاسم', initial: project['name'] as String)],
    );
    final name = values?.first.trim() ?? '';
    if (name.isEmpty || !mounted) return;

    await guard(context, () async {
      await DataService.renameProject(project['id'] as int, name);
      await _load();
    });
  }

  Future<void> _delete(int id) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await DataService.deleteProject(id);
      await _load();
    });
  }

  Widget _card(Map<String, Object?> project) {
    final id = project['id'];
    bool ofProject(Map<String, Object?> row) => row['project_id'] == id;
    bool isCompany(Map<String, Object?> row) =>
        row['source'] == Source.companies.label;

    final works = _works.where(ofProject);
    final value = sumOf(works.where(isCompany), 'total');
    final cost = sumOf(works.where((row) => !isCompany(row)), 'total') +
        sumOf(_expenses.where(ofProject), 'amount');
    final received =
        sumOf(_payments.where(ofProject).where(isCompany), 'amount');
    final profit = value - cost;

    return Card(
      child: ListTile(
        title: Text(
          project['name'] as String,
          style: const TextStyle(fontSize: 20),
        ),
        subtitle: Text(
          'قيمة الشغل: ${formatNumber(value)}\n'
          'التكلفة: ${formatNumber(cost)}\n'
          'المقبوض: ${formatNumber(received)}\n'
          '${profit >= 0 ? 'الربح' : 'الخسارة'}: ${formatNumber(profit.abs())}',
        ),
        leading: Icon(
          Icons.apartment,
          color: profit >= 0 ? Colors.green : Colors.red,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (Session.can(Permission.editRecords))
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _rename(project),
              ),
            if (Session.can(Permission.deleteRecords))
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _delete(id as int),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المشاريع'),
        actions: [
          if (Session.can(Permission.manageLists))
            IconButton(icon: const Icon(Icons.add), onPressed: _add),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final project in _projects) _card(project)],
      ),
    );
  }
}
