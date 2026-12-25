import 'package:flutter/material.dart';

import '../../../utils/crew.dart';
import '../../../utils/format.dart';
import '../../../widgets/records_table.dart';
import '../../../widgets/search_field.dart';

/// The searchable list of work done.
class WorkTab extends StatefulWidget {
  const WorkTab({
    super.key,
    required this.works,
    required this.onAdd,
    this.onAddItem,
    this.crew = false,
    this.onEdit,
    this.onDelete,
  });

  final List<Map<String, Object?>> works;
  final VoidCallback onAdd;

  /// Adds a line that is not counted in دقات, on a crew account.
  final VoidCallback? onAddItem;
  final bool crew;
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
    final rows = widget.crew ? crewRows(widget.works) : widget.works;
    final visible = rows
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
              child: Text(widget.crew ? 'إضافة دقات' : 'إضافة شغل'),
            ),
            if (widget.onAddItem != null) ...[
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: widget.onAddItem,
                child: const Text('إضافة بند تاني'),
              ),
            ],
          ],
        ),
        if (widget.crew)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'إجمالي الدقات بالألف: '
              '${formatQuantity(crewShots(widget.works))}',
            ),
          ),
        Expanded(
          child: RecordsTable(
            columns: widget.crew
                ? crewColumns
                : const {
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
