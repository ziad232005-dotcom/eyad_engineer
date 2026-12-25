import 'package:flutter/material.dart';

import '../utils/format.dart';
import 'panel.dart';

/// An extra button shown on each row of a [RecordsTable].
class RowAction {
  const RowAction(this.icon, this.tooltip, this.onPressed);

  final IconData icon;
  final String tooltip;
  final void Function(Map<String, Object?> row) onPressed;
}

/// A scrollable table with optional buttons on each row.
class RecordsTable extends StatelessWidget {
  const RecordsTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onEdit,
    this.onDelete,
    this.actions = const [],
  });

  /// Database column name mapped to its heading.
  final Map<String, String> columns;
  final List<Map<String, Object?>> rows;
  final void Function(Map<String, Object?> row)? onEdit;
  final void Function(Map<String, Object?> row)? onDelete;
  final List<RowAction> actions;

  @override
  Widget build(BuildContext context) {
    final hasActions = onEdit != null || onDelete != null || actions.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Panel(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            // At least as wide as the page, and wider when it has to be.
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth - 2),
              child: _table(hasActions),
            ),
          ),
        ),
      ),
    );
  }

  Widget _table(bool hasActions) {
    return DataTable(
      columns: [
        for (final heading in columns.values) DataColumn(label: Text(heading)),
        if (hasActions) const DataColumn(label: Text('التحكم')),
      ],
      rows: [
        for (final row in rows)
          DataRow(
            cells: [
              for (final column in columns.keys)
                DataCell(Text(_cell(row[column]))),
              if (hasActions) DataCell(_buttons(row)),
            ],
          ),
      ],
    );
  }

  static String _cell(Object? value) =>
      value is num ? formatQuantity(value) : '${value ?? ''}';

  Widget _buttons(Map<String, Object?> row) {
    return Row(
      children: [
        for (final action in actions)
          IconButton(
            icon: Icon(action.icon),
            tooltip: action.tooltip,
            onPressed: () => action.onPressed(row),
          ),
        if (onEdit != null)
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'تعديل',
            onPressed: () => onEdit!(row),
          ),
        if (onDelete != null)
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'حذف',
            onPressed: () => onDelete!(row),
          ),
      ],
    );
  }
}
