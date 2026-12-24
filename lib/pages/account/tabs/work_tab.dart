import 'package:flutter/material.dart';

import '../../../widgets/records_table.dart';
import '../../../widgets/search_field.dart';

/// The searchable list of work done.
class WorkTab extends StatefulWidget {
  const WorkTab({
    super.key,
    required this.works,
    required this.onAdd,
    this.onEdit,
    this.onDelete,
  });

  final List<Map<String, Object?>> works;
  final VoidCallback onAdd;
  final void Function(Map<String, Object?> row)? onEdit;
  final void Function(Map<String, Object?> row)? onDelete;

  @override
  State<WorkTab> createState() => _WorkTabState();
}

class _WorkTabState extends State<WorkTab> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final query = _search.toLowerCase();
    final visible = widget.works
        .where(
          (work) => '${work['description']} ${work['note']} ${work['project']}'
              .toLowerCase()
              .contains(query),
        )
        .toList();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SearchField(
                onChanged: (value) => setState(() => _search = value),
              ),
            ),
            ElevatedButton(
              onPressed: widget.onAdd,
              child: const Text('إضافة شغل'),
            ),
          ],
        ),
        Expanded(
          child: RecordsTable(
            columns: const {
              'date': 'التاريخ',
              'project': 'المشروع',
              'description': 'البيان',
              'qty': 'الكمية',
              'price': 'السعر',
              'total': 'الإجمالي',
              'note': 'ملاحظات',
            },
            rows: visible,
            onEdit: widget.onEdit,
            onDelete: widget.onDelete,
          ),
        ),
      ],
    );
  }
}
