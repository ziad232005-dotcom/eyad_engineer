import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A full-width table with a gold header and lines between rows.
class SimpleTable extends StatelessWidget {
  const SimpleTable({
    super.key,
    required this.headers,
    required this.rows,
    this.total,
    this.columnWidths = const {},
    this.columnLines = false,
  });

  final List<String> headers;
  final List<List<Widget>> rows;

  /// A last row set apart from the others.
  final List<Widget>? total;
  final Map<int, TableColumnWidth> columnWidths;
  final bool columnLines;

  TableRow _row(List<Widget> cells, [Decoration? decoration]) {
    return TableRow(
      decoration: decoration,
      children: [
        for (final cell in cells)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: cell,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const line = BorderSide(color: AppColors.border);

    return Table(
      columnWidths: columnWidths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(
        horizontalInside: line,
        verticalInside: columnLines
            ? const BorderSide(color: AppColors.outline)
            : BorderSide.none,
      ),
      children: [
        _row([
          for (final header in headers)
            Text(
              header,
              style: const TextStyle(
                color: AppColors.goldLight,
                fontWeight: FontWeight.bold,
              ),
            ),
        ], const BoxDecoration(color: AppColors.tableHeader)),
        for (final row in rows) _row(row),
        if (total != null)
          _row(
            total!,
            const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.gold, width: 2)),
            ),
          ),
      ],
    );
  }
}
