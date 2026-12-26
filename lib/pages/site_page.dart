import 'package:flutter/material.dart';

import '../security/permissions.dart';
import '../services/data_service.dart';
import '../utils/format.dart';
import '../utils/site_totals.dart';
import '../widgets/dialogs.dart';
import '../widgets/page_header.dart';
import '../widgets/panel.dart';
import '../widgets/simple_table.dart';
import 'account/account_link.dart';
import 'people/source.dart';

/// Who worked on one site, with what each did and was paid there.
class SitePage extends StatefulWidget {
  const SitePage({super.key, required this.id, required this.name});

  final Object id;
  final String name;

  @override
  State<SitePage> createState() => _SitePageState();
}

class _SitePageState extends State<SitePage> {
  List<SiteLine> _lines = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => guard(context, () async {
    final lines = buildSiteLines(
      projectId: widget.id,
      works: await DataService.getWorks(),
      payments: await DataService.getPayments(),
      sources: [
        Source.workers.label,
        Source.suppliers.label,
        if (Session.can(Permission.viewCompanies)) Source.companies.label,
      ],
    );
    if (mounted) setState(() => _lines = lines);
  });

  Widget _table() {
    return Panel(
      child: SimpleTable(
        headers: const ['الاسم', 'النوع', 'الشغل', 'المدفوع'],
        rows: [
          for (final line in _lines)
            [
              AccountLink(
                name: line.name,
                source: Source.fromLabel(line.source),
                onClosed: _load,
              ),
              Text(line.source),
              Text('${formatNumber(line.work)} ج.م'),
              Text('${formatNumber(line.paid)} ج.م'),
            ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          PageHeader(
            title: widget.name,
            subtitle: 'اللي اشتغلوا في الموقع',
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('رجوع'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_lines.isEmpty)
            const Center(child: Text('لسه مفيش شغل على الموقع ده'))
          else
            _table(),
        ],
      ),
    );
  }
}
