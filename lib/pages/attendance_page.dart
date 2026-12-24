import 'package:flutter/material.dart';

import '../services/data_service.dart';
import '../utils/format.dart';
import '../utils/projects.dart';
import '../widgets/dialogs.dart';

/// Ticks who came to work; each tick adds one day at the worker's wage.
class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  String _date = today();
  String _project = '';
  List<String> _workers = [];
  List<Map<String, Object?>> _projects = [];
  Set<String> _present = {};
  final Set<String> _selected = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final date = _date;
    final workers = await DataService.getWorkers();
    final projects = await DataService.getProjects();
    final present = await DataService.getPresent(date);

    // Ignores the answer if another date was picked meanwhile.
    if (!mounted || date != _date) return;
    setState(() {
      _workers = [for (final worker in workers) worker['name'] as String];
      _projects = projects;
      _present = present;
    });
  });

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_date),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _date = picked.toString().split(' ').first;
      _present = {};
      _selected.clear();
    });
    await _load();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await guard(context, () async {
      final skipped = await DataService.recordAttendance(
        _date,
        _selected,
        int.tryParse(_project),
      );
      _selected.clear();
      await _load();
      if (mounted) {
        showMessage(
          context,
          skipped.isEmpty
              ? 'اتسجل الحضور'
              : 'مالهمش يومية متسجلة: ${skipped.join('، ')}',
        );
      }
    });
    if (mounted) setState(() => _saving = false);
  }

  Widget _worker(String name) {
    final recorded = _present.contains(name);

    return CheckboxListTile(
      title: Text(name),
      subtitle: recorded ? const Text('متسجل') : null,
      value: recorded || _selected.contains(name),
      onChanged: recorded
          ? null
          : (checked) => setState(
              () => checked == true
                  ? _selected.add(name)
                  : _selected.remove(name),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('يومية العمال')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.date_range),
                  label: Text(_date),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _project,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'المشروع'),
                    items: [
                      for (final choice in projectChoices(_projects).entries)
                        DropdownMenuItem(
                          value: choice.key,
                          child: Text(choice.value),
                        ),
                    ],
                    onChanged: (value) => _project = value ?? '',
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [for (final name in _workers) _worker(name)],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: _saving || _selected.isEmpty ? null : _save,
              child: Text('تسجيل حضور ${_selected.length}'),
            ),
          ),
        ],
      ),
    );
  }
}
