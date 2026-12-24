import 'package:flutter/material.dart';

import '../services/data_service.dart';
import '../utils/dues.dart';
import '../utils/format.dart';
import '../widgets/dialogs.dart';
import 'account/account_page.dart';
import 'people/source.dart';

/// Who owes us, and whom we owe.
class DuesPage extends StatefulWidget {
  const DuesPage({super.key});

  @override
  State<DuesPage> createState() => _DuesPageState();
}

class _DuesPageState extends State<DuesPage> {
  List<Due> _dues = [];
  Map<(String, String), String> _dates = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final accounts = await DataService.getAccounts();
    final dues = calculateDues(
      [...await DataService.getWorks(), ...accounts],
      await DataService.getPayments(),
      companySource: Source.companies.label,
    );
    if (mounted) {
      setState(() {
        _dues = dues;
        _dates = {
          for (final account in accounts)
            (account['name'] as String, account['source'] as String):
                account['due_date'] as String,
        };
      });
    }
  });

  Future<void> _openAccount(Due due) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AccountPage(
          name: due.name,
          source: Source.values.firstWhere((s) => s.label == due.source),
        ),
      ),
    );
    // A payment may have been recorded there.
    if (mounted) await _load();
  }

  String _dateOf(Due due) => _dates[(due.name, due.source)] ?? '';

  Widget _tile(Due due, Color color) {
    final date = _dateOf(due);
    final late = isDue(date, today());

    return Card(
      child: ListTile(
        title: Text(due.name),
        onTap: () => _openAccount(due),
        leading: late ? const Icon(Icons.warning, color: Colors.amber) : null,
        subtitle: Text(
          [
            due.source,
            if (date.isNotEmpty) '${late ? 'مستحق من' : 'ميعاده'} $date',
          ].join(' - '),
        ),
        trailing: Text(
          formatNumber(due.amount),
          style: TextStyle(color: color, fontSize: 18),
        ),
      ),
    );
  }

  Widget _list({required bool owedToUs}) {
    final dues = _dues.where((due) => due.owedToUs == owedToUs).toList();
    final total = dues.fold(0.0, (sum, due) => sum + due.amount);
    final color = owedToUs ? Colors.green : Colors.red;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(
          'الإجمالي: ${formatNumber(total)}',
          style: TextStyle(color: color, fontSize: 20),
        ),
        // Arrived dates come first, the rest stay ordered by amount.
        for (final due in dues)
          if (isDue(_dateOf(due), today())) _tile(due, color),
        for (final due in dues)
          if (!isDue(_dateOf(due), today())) _tile(due, color),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المتأخرات'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'ليك عند الناس'),
              Tab(text: 'عليك للناس'),
            ],
          ),
        ),
        body: TabBarView(
          children: [_list(owedToUs: true), _list(owedToUs: false)],
        ),
      ),
    );
  }
}
