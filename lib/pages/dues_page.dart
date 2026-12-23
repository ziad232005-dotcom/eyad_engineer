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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final dues = calculateDues(
      await DataService.getWorks(),
      await DataService.getPayments(),
      companySource: Source.companies.label,
    );
    if (mounted) setState(() => _dues = dues);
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
        for (final due in dues)
          Card(
            child: ListTile(
              title: Text(due.name),
              onTap: () => _openAccount(due),
              subtitle: Text(due.source),
              trailing: Text(
                formatNumber(due.amount),
                style: TextStyle(color: color, fontSize: 18),
              ),
            ),
          ),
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
