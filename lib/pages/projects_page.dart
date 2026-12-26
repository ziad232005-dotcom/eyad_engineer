import 'package:flutter/material.dart';

import '../security/permissions.dart';
import '../services/data_service.dart';
import '../utils/format.dart';
import '../utils/parse_number.dart';
import '../widgets/dialogs.dart';
import 'people/source.dart';
import 'site_page.dart';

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
      title: 'موقع جديد',
      fields: const [FormFieldSpec('اسم الموقع')],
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
      title: 'تعديل الموقع',
      fields: [
        FormFieldSpec('الاسم', initial: project['name'] as String),
        FormFieldSpec(
          'ميزانية التكلفة (اختياري)',
          initial: project['budget'] == 0 ? '' : '${project['budget']}',
        ),
      ],
    );
    final name = values?.first.trim() ?? '';
    if (name.isEmpty || !mounted) return;

    await guard(context, () async {
      final text = values![1].trim();
      final budget = text.isEmpty ? 0.0 : parsePositiveNumber(text);
      if (budget == null) throw const DataError('اكتب ميزانية صحيحة');

      await DataService.updateProject(
        project['id'] as int,
        name: name,
        budget: budget,
      );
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

  Future<void> _open(Map<String, Object?> project) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            SitePage(id: project['id']!, name: project['name'] as String),
      ),
    );
    if (mounted) await _load();
  }

  Widget _card(Map<String, Object?> project) {
    final id = project['id'];
    bool ofProject(Map<String, Object?> row) => row['project_id'] == id;
    bool isCompany(Map<String, Object?> row) =>
        row['source'] == Source.companies.label;

    final works = _works.where(ofProject);
    final value = sumOf(works.where(isCompany), 'total');
    final cost =
        sumOf(works.where((row) => !isCompany(row)), 'total') +
        sumOf(_expenses.where(ofProject), 'amount');
    final received = sumOf(
      _payments.where(ofProject).where(isCompany),
      'amount',
    );
    final profit = value - cost;
    final budget = (project['budget'] as num?)?.toDouble() ?? 0;
    final used = budget > 0 ? cost / budget : 0.0;
    final budgetColor = used > 1
        ? Colors.red
        : used >= 0.8
        ? Colors.amber
        : Colors.green;

    return Card(
      child: ListTile(
        onTap: () => _open(project),
        title: Text(
          project['name'] as String,
          style: const TextStyle(fontSize: 20),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'قيمة الشغل: ${formatNumber(value)}\n'
              'التكلفة: ${formatNumber(cost)}\n'
              'المقبوض: ${formatNumber(received)}\n'
              '${profit >= 0 ? 'الربح' : 'الخسارة'}: '
              '${formatNumber(profit.abs())}',
            ),
            if (budget > 0) ...[
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: used.clamp(0, 1).toDouble(),
                color: budgetColor,
              ),
              Text(
                'اتصرف ${(used * 100).round()}% من ميزانية '
                '${formatNumber(budget)}'
                '${used > 1
                    ? ' - عديت الميزانية'
                    : used >= 0.8
                    ? ' - قربت تخلص'
                    : ''}',
                style: TextStyle(color: budgetColor),
              ),
            ],
          ],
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
        title: const Text('المواقع'),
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
