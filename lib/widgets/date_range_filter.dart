import 'package:flutter/material.dart';

import '../utils/date_range.dart';

/// Buttons to pick a period or go back to all dates.
class DateRangeFilter extends StatelessWidget {
  const DateRangeFilter({
    super.key,
    required this.range,
    required this.onChanged,
  });

  final DateTimeRange? range;
  final ValueChanged<DateTimeRange?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: range,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final selected = range;

    return Wrap(
      spacing: 8,
      alignment: WrapAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: () => _pick(context),
          icon: const Icon(Icons.date_range),
          label: Text(
            selected == null
                ? 'اختر الفترة'
                : '${formatDay(selected.start)} - ${formatDay(selected.end)}',
          ),
        ),
        if (selected != null)
          TextButton(
            onPressed: () => onChanged(null),
            child: const Text('عرض كل التواريخ'),
          ),
      ],
    );
  }
}
