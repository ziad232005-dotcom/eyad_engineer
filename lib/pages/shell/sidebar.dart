import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/site_service.dart';
import '../../theme/app_colors.dart';
import 'sections.dart';

/// The list of sections that stays beside every page.
class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onChangePassword,
    required this.onSignOut,
  });

  static const homeTitle = 'الرئيسية';

  /// Title of the open section.
  final String selected;

  /// Called with null for the home page.
  final ValueChanged<AppSection?> onSelect;
  final VoidCallback onChangePassword;
  final VoidCallback onSignOut;

  Widget _item(String title, IconData icon, AppSection? section) {
    final active = title == selected;
    final color = active ? AppColors.background : AppColors.text;

    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      selected: active,
      selectedTileColor: AppColors.gold,
      leading: Icon(icon, size: 20, color: color),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: active ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () => onSelect(section),
    );
  }

  Widget _brand() {
    return const Row(
      spacing: 10,
      children: [
        Image(
          image: AssetImage('assets/logo_mark.png'),
          width: 52,
          height: 52,
          filterQuality: FilterQuality.medium,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'إياد إنجنير',
                style: TextStyle(
                  color: AppColors.goldLight,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                'للمقاولات والتوريدات',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sitePicker() {
    return ValueListenableBuilder(
      valueListenable: SiteService.sites,
      builder: (context, sites, _) => ValueListenableBuilder(
        valueListenable: SiteService.current,
        builder: (context, current, _) => DropdownButtonFormField<int>(
          // A new key shows a site chosen from elsewhere.
          key: ValueKey((current, sites.length)),
          initialValue: sites.any((site) => site.id == current)
              ? current
              : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'الموقع'),
          items: [
            for (final site in sites)
              DropdownMenuItem(value: site.id, child: Text(site.name)),
          ],
          onChanged: (id) {
            if (id != null) SiteService.open(id);
          },
        ),
      ),
    );
  }

  Widget _user() {
    final user = Session.current;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              user == null ? '' : '${user.username} - ${user.role.label}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.password),
            tooltip: 'تغيير كلمة المرور',
            onPressed: onChangePassword,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: SizedBox(
        width: 248,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _brand(),
                  const SizedBox(height: 16),
                  _sitePicker(),
                  const SizedBox(height: 12),
                  _item(homeTitle, Icons.home, null),
                  for (final group in sectionGroups)
                    if (group.sections.any((s) => s.isAllowed)) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
                        child: Text(
                          group.title,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      for (final section in group.sections)
                        if (section.isAllowed)
                          _item(section.title, section.icon, section),
                    ],
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            _user(),
          ],
        ),
      ),
    );
  }
}
