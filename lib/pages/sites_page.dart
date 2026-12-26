import 'package:flutter/material.dart';

import '../security/permissions.dart';
import '../services/site_service.dart';
import '../theme/app_colors.dart';
import '../widgets/dialogs.dart';
import '../widgets/page_header.dart';

/// The sites of the company. Each one has its own people, money and stock.
class SitesPage extends StatelessWidget {
  const SitesPage({super.key});

  Future<String?> _askName(
    BuildContext context,
    String title, [
    String initial = '',
  ]) async {
    final values = await showFormPage(
      context,
      title: title,
      fields: [FormFieldSpec('اسم الموقع', initial: initial)],
    );
    final name = values?.first.trim() ?? '';
    return name.isEmpty ? null : name;
  }

  Future<void> _add(BuildContext context) async {
    final name = await _askName(context, 'موقع جديد');
    if (name == null || !context.mounted) return;

    await guard(context, () => SiteService.add(name));
  }

  Future<void> _rename(BuildContext context, Site site) async {
    final name = await _askName(context, 'تعديل اسم الموقع', site.name);
    if (name == null || name == site.name || !context.mounted) return;

    await guard(context, () => SiteService.rename(site.id, name));
  }

  Widget _card(BuildContext context, Site site) {
    final open = site.id == SiteService.current.value;

    return Card(
      child: ListTile(
        leading: Icon(
          Icons.apartment,
          color: open ? AppColors.goldLight : AppColors.muted,
        ),
        title: Text(site.name, style: const TextStyle(fontSize: 20)),
        subtitle: open ? const Text('مفتوح دلوقتي') : null,
        onTap: open ? null : () => SiteService.open(site.id),
        trailing: Session.can(Permission.editRecords)
            ? IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'تعديل الاسم',
                onPressed: () => _rename(context, site),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: SiteService.sites,
        builder: (context, sites, _) => ListView(
          padding: const EdgeInsets.all(28),
          children: [
            PageHeader(
              title: 'المواقع',
              subtitle: 'كل موقع له ناسه وحساباته وخزنته. دوس عليه عشان تفتحه',
              actions: [
                if (Session.can(Permission.manageLists))
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('موقع جديد'),
                    onPressed: () => _add(context),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            for (final site in sites) _card(context, site),
          ],
        ),
      ),
    );
  }
}
