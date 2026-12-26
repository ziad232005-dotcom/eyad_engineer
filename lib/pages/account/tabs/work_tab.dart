import 'package:flutter/material.dart';

import '../../../utils/crew.dart';
import '../../../utils/format.dart';
import '../../../utils/mason.dart';
import '../../../utils/retention.dart';
import '../../../widgets/records_table.dart';
import '../../../widgets/search_field.dart';

/// The searchable list of work done.
class WorkTab extends StatefulWidget {
  const WorkTab({
    super.key,
    required this.works,
    required this.onAdd,
    this.onAddItem,
    this.onRelease,
    this.crew = false,
    this.mason = false,
    this.onEdit,
    this.onDelete,
  });

  final List<Map<String, Object?>> works;
  final VoidCallback onAdd;

  /// Adds a line that is not counted in دقات, on a crew account.
  final VoidCallback? onAddItem;
  final bool crew;
  final bool mason;

  /// Releases the retention; null when nothing is held.
  final VoidCallback? onRelease;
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
    final holds = heldRetention(widget.works) != 0;
    final rows = widget.mason
        ? masonWorkRows(widget.works)
        : [
            for (final row
                in widget.crew ? crewRows(widget.works) : widget.works)
              {...row, if (row['retention'] == 0) 'retention': ''},
          ];
    final visible = rows
        .where(
          (work) => '${work['description']} ${work['note']}'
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
            if (widget.onRelease != null) ...[
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: widget.onRelease,
                child: const Text('فك الضمان'),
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
            columns: widget.mason
                ? masonWorkColumns
                : widget.crew
                ? crewColumns
                : {
                    'date': 'التاريخ',
                    'description': 'البيان',
                    'qty': 'الكمية',
                    'price': 'السعر',
                    'total': 'الإجمالي',
                    if (holds) 'retention': 'ضمان أعمال',
                    'note': 'ملاحظات',
                  },
            rows: visible,
            onEdit: widget.onEdit == null
                ? null
                : (row) => widget.onEdit!(_stored(row)),
            onDelete: widget.onDelete,
          ),
        ),
      ],
    );
  }

  Map<String, Object?> _stored(Map<String, Object?> shown) =>
      widget.works.firstWhere((work) => work['id'] == shown['id']);
}
