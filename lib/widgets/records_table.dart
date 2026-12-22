import 'package:flutter/material.dart';

/// A scrollable table with optional edit and delete buttons on each row.
class RecordsTable extends StatelessWidget {
  const RecordsTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onEdit,
    this.onDelete,
  });

  /// Database column name mapped to its heading.
  final Map<String, String> columns;
  final List<Map<String, Object?>> rows;
  final void Function(Map<String, Object?> row)? onEdit;
  final void Function(Map<String, Object?> row)? onDelete;

  @override
  Widget build(BuildContext context) {
    final hasActions = onEdit != null || onDelete != null;

    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            for (final heading in columns.values)
              DataColumn(label: Text(heading)),
            if (hasActions) const DataColumn(label: Text('التحكم')),
          ],
          rows: [
            for (final row in rows)
              DataRow(
                cells: [
                  for (final column in columns.keys)
                    DataCell(Text('${row[column] ?? ''}')),
                  if (hasActions)
                    DataCell(
                      Row(
                        children: [
                          if (onEdit != null)
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => onEdit!(row),
                            ),
                          if (onDelete != null)
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => onDelete!(row),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
