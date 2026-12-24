import 'package:flutter/material.dart';

import '../security/permissions.dart';
import '../services/data_service.dart';
import '../utils/format.dart';
import '../utils/parse_number.dart';
import '../utils/projects.dart';
import '../utils/stock.dart';
import '../widgets/dialogs.dart';
import '../widgets/records_table.dart';

/// Materials that came into the store and went out to the sites.
class MaterialsPage extends StatefulWidget {
  const MaterialsPage({super.key});

  @override
  State<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends State<MaterialsPage> {
  static const _units = ['قطعة', 'شيكارة', 'طن', 'متر', 'متر مكعب', 'نقلة'];

  List<Map<String, Object?>> _movements = [];
  List<Map<String, Object?>> _projects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final movements = await DataService.getMaterials();
    final projects = await DataService.getProjects();
    if (mounted) {
      setState(() {
        _movements = movements;
        _projects = projects;
      });
    }
  });

  Future<void> _move({required bool incoming}) async {
    final stocks = stockBalances(_movements).where((s) => s.qty > 0).toList();
    if (!incoming && stocks.isEmpty) {
      showMessage(context, 'المخزن فاضي');
      return;
    }

    final values = await showFormDialog(
      context,
      title: incoming ? 'وارد للمخزن' : 'منصرف من المخزن',
      fields: [
        FormFieldSpec.date('التاريخ', initial: today()),
        FormFieldSpec.choice('المشروع', choices: projectChoices(_projects)),
        if (incoming) ...[
          const FormFieldSpec('اسم الخامة'),
          FormFieldSpec.choice(
            'الوحدة',
            choices: {for (final unit in _units) unit: unit},
            initial: _units.first,
          ),
        ] else
          FormFieldSpec.choice(
            'الخامة',
            choices: {
              for (var i = 0; i < stocks.length; i++)
                '$i':
                    '${stocks[i].name} '
                    '(${formatNumber(stocks[i].qty)} ${stocks[i].unit})',
            },
            initial: '0',
          ),
        const FormFieldSpec('الكمية'),
        const FormFieldSpec('ملاحظات'),
      ],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      final Stock? chosen = incoming ? null : stocks[int.parse(values[2])];
      final name = chosen?.name ?? values[2].trim();
      final unit = chosen?.unit ?? values[3];
      final qty = parsePositiveNumber(values[incoming ? 4 : 3]);
      if (name.isEmpty || qty == null) {
        throw const DataError('اكتب اسم الخامة وكمية صحيحة');
      }

      await DataService.addMaterial({
        'date': values[0],
        'project_id': int.tryParse(values[1]),
        'name': name,
        'unit': unit,
        'qty': qty,
        'incoming': incoming ? 1 : 0,
        'note': values.last,
      });
      await _load();
    });
  }

  Future<void> _delete(int id) async {
    if (!await confirmDelete(context) || !mounted) return;

    await guard(context, () async {
      await DataService.deleteMaterial(id);
      await _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final row in withProjectNames(_movements, _projects))
        {...row, 'type': row['incoming'] == 1 ? 'وارد' : 'منصرف'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('مخزن الخامات')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () => _move(incoming: true),
                  child: const Text('وارد'),
                ),
                ElevatedButton(
                  onPressed: () => _move(incoming: false),
                  child: const Text('منصرف'),
                ),
                for (final stock in stockBalances(_movements))
                  Chip(
                    label: Text(
                      '${stock.name}: ${formatNumber(stock.qty)} ${stock.unit}',
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RecordsTable(
              columns: const {
                'date': 'التاريخ',
                'type': 'الحركة',
                'name': 'الخامة',
                'qty': 'الكمية',
                'unit': 'الوحدة',
                'project': 'المشروع',
                'note': 'ملاحظات',
              },
              rows: rows,
              onDelete: Session.can(Permission.deleteRecords)
                  ? (row) => _delete(row['id'] as int)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
