import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/site_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/format.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/page_header.dart';
import '../../widgets/stat_tile.dart';
import 'dashboard_data.dart';
import 'due_dates_panel.dart';
import 'money_overview.dart';

/// The home page. Give it a new key to reload the figures.
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.onOpenPayroll,
    required this.onOpenAttendance,
  });

  final VoidCallback onOpenPayroll;
  final VoidCallback onOpenAttendance;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardData? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final data = await DashboardData.load();
    if (mounted) setState(() => _data = data);
  });

  Widget _counts(DashboardData data) {
    Widget tile(String title, int count, {String? note}) =>
        StatTile(title: title, value: '$count', note: note);

    return StatRow(
      tiles: [
        tile(
          'العمال',
          data.workers,
          note: 'اشتغل منهم الشهر ده: ${data.activeWorkers}',
        ),
        tile('الموردين', data.suppliers),
        if (data.companies != null) tile('الشركات', data.companies!),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          PageHeader(
            title: 'الرئيسية',
            subtitle:
                '${SiteService.currentName}  |  ${today()}  |  '
                '${Session.current?.role.label ?? ''}',
            actions: [
              ElevatedButton(
                onPressed: widget.onOpenAttendance,
                child: const Text('تسجيل يومية العمال'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (data == null)
            const Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            )
          else ...[
            if (data.money != null) ...[
              MoneyOverview(money: data.money!),
              const SizedBox(height: 14),
            ],
            _counts(data),
            if (data.money != null) ...[
              const SizedBox(height: 14),
              DueDatesPanel(
                dueDates: data.dueDates,
                onOpenPayroll: widget.onOpenPayroll,
                onChanged: _load,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
