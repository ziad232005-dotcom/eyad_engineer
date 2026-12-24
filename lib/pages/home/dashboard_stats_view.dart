import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/data_service.dart';
import '../../utils/dashboard_stats.dart';
import '../../utils/dues.dart';
import '../../utils/format.dart';
import '../../widgets/card_grid.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/stat_card.dart';
import '../people/source.dart';

/// Head counts for everyone, and money totals for finance roles.
/// Give it a new key to reload the figures.
class DashboardStatsView extends StatefulWidget {
  const DashboardStatsView({super.key});

  @override
  State<DashboardStatsView> createState() => _DashboardStatsViewState();
}

class _DashboardStatsViewState extends State<DashboardStatsView> {
  List<Widget> _people = [];
  List<Widget> _money = [];

  @override
  void initState() {
    super.initState();
    guard(context, _load);
  }

  Future<void> _load() async {
    final workers = await DataService.getWorkers();
    final suppliers = await DataService.getSuppliers();
    final works = await DataService.getWorks();

    final active = activePeople(
      works,
      source: Source.workers.label,
      month: DateTime.now(),
    );
    final people = <Widget>[
      _count(
        'العمال',
        workers.length,
        Icons.engineering,
        Colors.blue,
        note: 'اشتغل منهم الشهر ده: $active',
      ),
      _count('الموردين', suppliers.length, Icons.store, Colors.green),
    ];

    if (Session.can(Permission.viewCompanies)) {
      final companies = await DataService.getCompanies();
      people.add(
        _count('الشركات', companies.length, Icons.business, Colors.orange),
      );
    }

    var money = <Widget>[];
    if (Session.can(Permission.viewFinance)) {
      final projects = await DataService.getProjects();
      people.add(
        _count('المشاريع', projects.length, Icons.apartment, Colors.teal),
      );

      final accounts = await DataService.getAccounts();
      final payments = await DataService.getPayments();
      final due = calculateDues(
        [...works, ...accounts],
        payments,
        companySource: Source.companies.label,
      );
      final dueNow = accounts.where(
        (account) =>
            isDue(account['due_date'] as String, today()) &&
            due.any(
              (d) => d.name == account['name'] && d.source == account['source'],
            ),
      );
      people.add(
        _count('مواعيد مستحقة', dueNow.length, Icons.alarm, Colors.amber),
      );

      final stats = MoneyStats.from(
        works: works,
        openings: accounts,
        payments: payments,
        expenses: await DataService.getExpenses(),
        companySource: Source.companies.label,
      );
      money = [
        _amount(
          'رصيد الخزنة',
          stats.cashBalance,
          Icons.account_balance_wallet,
          Colors.amber,
        ),
        _amount(
          'إجمالي المقبوض',
          stats.received,
          Icons.south_west,
          Colors.green,
        ),
        _amount(
          'إجمالي المصروف',
          stats.spent,
          Icons.north_east,
          Colors.redAccent,
        ),
        _amount(
          'ليك عند الناس',
          stats.owedToUs,
          Icons.call_received,
          Colors.lightGreen,
        ),
        _amount('عليك للناس', stats.weOwe, Icons.call_made, Colors.deepOrange),
      ];
    }

    if (mounted) {
      setState(() {
        _people = people;
        _money = money;
      });
    }
  }

  Widget _count(
    String title,
    int count,
    IconData icon,
    Color color, {
    String? note,
  }) => StatCard(
    title: title,
    value: '$count',
    icon: icon,
    color: color,
    note: note,
  );

  Widget _amount(String title, double value, IconData icon, Color color) =>
      StatCard(
        title: title,
        value: '${formatNumber(value)} ج.م',
        icon: icon,
        color: color,
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardGrid(children: _people),
        if (_money.isNotEmpty) ...[
          const SizedBox(height: 12),
          CardGrid(children: _money),
        ],
      ],
    );
  }
}
