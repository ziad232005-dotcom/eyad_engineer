import 'package:flutter/material.dart';

import '../security/permissions.dart';
import '../services/api_service.dart';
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
        final projects = await ApiService.getProjects();
        final works = await ApiService.getWorks();
        final payments = await ApiService.getPayments();
        final expenses = await ApiService.getExpenses();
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
      await ApiService.addProject(name);
      await _load();
    });
  }

  Future<void> _delete(int id) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await ApiService.deleteProject(id);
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
        trailing: Session.can(Permission.deleteRecords)
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _delete(id as int),
              )
            : null,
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
