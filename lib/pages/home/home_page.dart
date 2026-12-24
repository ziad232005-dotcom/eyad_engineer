import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/auth_service.dart';
import '../../services/backup_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/card_grid.dart';
import '../../widgets/dialogs.dart';
import '../admin/admin_page.dart';
import '../attendance_page.dart';
import '../materials_page.dart';
import '../payroll/payroll_page.dart';
import '../auth/login_page.dart';
import '../cash/cash_box_page.dart';
import '../dues_page.dart';
import '../expenses_page.dart';
import '../projects_page.dart';
import 'dashboard_stats_view.dart';
import '../financial_summary_page.dart';
import '../people/categories_page.dart';
import '../people/people_page.dart';
import '../people/source.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Changing the key rebuilds the figures with fresh data.
  Key _statsKey = UniqueKey();

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() => _statsKey = UniqueKey());
  }

  Widget _card(String title, IconData icon, Color color, Widget page) {
    return AppCard(
      title: title,
      icon: icon,
      iconColor: color,
      onTap: () => _open(page),
    );
  }

  Future<void> _changePassword() async {
    final values = await showFormDialog(
      context,
      title: 'تغيير كلمة المرور',
      fields: const [
        FormFieldSpec('كلمة المرور الحالية', obscure: true),
        FormFieldSpec('كلمة المرور الجديدة', obscure: true),
      ],
    );
    if (values == null || !mounted) return;

    await guard(context, () async {
      await AuthService.changeOwnPassword(values[0], values[1]);
      if (mounted) showMessage(context, 'اتغيرت');
    });
  }

  Future<void> _signOut() async {
    await BackupService.runAutomatic();
    AuthService.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Session.current;
    if (user == null) return const LoginPage();

    return Scaffold(
      appBar: AppBar(
        title: Text('${user.username} - ${user.role.label}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.password),
            tooltip: 'تغيير كلمة المرور',
            onPressed: () => _changePassword(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
            onPressed: () => _signOut(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DashboardStatsView(key: _statsKey),
              const SizedBox(height: 24),
              const Text(
                'الأقسام',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              CardGrid(
                minWidth: 180,
                children: [
                  _card(
                    'العمال',
                    Icons.engineering,
                    Colors.blue,
                    const CategoriesPage(source: Source.workers),
                  ),
                  _card(
                    'الموردين',
                    Icons.store,
                    Colors.green,
                    const CategoriesPage(source: Source.suppliers),
                  ),
                  _card(
                    'يومية العمال',
                    Icons.how_to_reg,
                    Colors.cyan,
                    const AttendancePage(),
                  ),
                  _card(
                    'مخزن الخامات',
                    Icons.inventory,
                    Colors.brown,
                    const MaterialsPage(),
                  ),
                  if (Session.can(Permission.viewCompanies))
                    _card(
                      'الشركات',
                      Icons.business,
                      Colors.orange,
                      const PeoplePage(source: Source.companies),
                    ),
                  if (Session.can(Permission.viewFinance)) ...[
                    _card(
                      'كشف المستحقات',
                      Icons.table_chart,
                      Colors.lightBlue,
                      const PayrollPage(),
                    ),
                    _card(
                      'المشاريع',
                      Icons.apartment,
                      Colors.teal,
                      const ProjectsPage(),
                    ),
                    _card(
                      'المصروفات العامة',
                      Icons.receipt_long,
                      Colors.redAccent,
                      const ExpensesPage(),
                    ),
                    _card(
                      'المتأخرات',
                      Icons.schedule,
                      Colors.amber,
                      const DuesPage(),
                    ),
                    _card(
                      'الخزنة',
                      Icons.account_balance_wallet,
                      Colors.grey,
                      const CashBoxPage(),
                    ),
                    _card(
                      'الملخص المالي',
                      Icons.pie_chart,
                      Colors.purple,
                      const FinancialSummaryPage(),
                    ),
                  ],
                  if (Session.can(Permission.manageUsers))
                    _card(
                      'الإدارة',
                      Icons.admin_panel_settings,
                      Colors.red,
                      const AdminPage(),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
