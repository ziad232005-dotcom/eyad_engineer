import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/dialogs.dart';
import '../admin/admin_page.dart';
import '../auth/login_page.dart';
import '../cash/cash_box_page.dart';
import '../dues_page.dart';
import '../expenses_page.dart';
import '../projects_page.dart';
import '../financial_summary_page.dart';
import '../people/categories_page.dart';
import '../people/people_page.dart';
import '../people/source.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _card(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget page,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: AppCard(
        title: title,
        icon: icon,
        iconColor: color,
        onTap: () => _open(context, page),
      ),
    );
  }

  Future<void> _changePassword(BuildContext context) async {
    final values = await showFormDialog(
      context,
      title: 'تغيير كلمة المرور',
      fields: const [
        FormFieldSpec('كلمة المرور الحالية', obscure: true),
        FormFieldSpec('كلمة المرور الجديدة', obscure: true),
      ],
    );
    if (values == null || !context.mounted) return;

    await guard(context, () async {
      await AuthService.changeOwnPassword(values[0], values[1]);
      if (context.mounted) showMessage(context, 'اتغيرت');
    });
  }

  void _signOut(BuildContext context) {
    AuthService.signOut();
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
            onPressed: () => _changePassword(context),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _card(
            context,
            'العمال',
            Icons.engineering,
            Colors.blue,
            const CategoriesPage(source: Source.workers),
          ),
          _card(
            context,
            'الموردين',
            Icons.store,
            Colors.green,
            const CategoriesPage(source: Source.suppliers),
          ),
          if (Session.can(Permission.viewCompanies))
            _card(
              context,
              'الشركات',
              Icons.business,
              Colors.orange,
              const PeoplePage(source: Source.companies),
            ),
          if (Session.can(Permission.viewFinance)) ...[
            _card(
              context,
              'المشاريع',
              Icons.apartment,
              Colors.teal,
              const ProjectsPage(),
            ),
            _card(
              context,
              'المصروفات العامة',
              Icons.receipt_long,
              Colors.redAccent,
              const ExpensesPage(),
            ),
            _card(
              context,
              'المتأخرات',
              Icons.schedule,
              Colors.amber,
              const DuesPage(),
            ),
            _card(
              context,
              'الخزنة',
              Icons.account_balance_wallet,
              Colors.grey,
              const CashBoxPage(),
            ),
            _card(
              context,
              'الملخص المالي',
              Icons.pie_chart,
              Colors.purple,
              const FinancialSummaryPage(),
            ),
          ],
          if (Session.can(Permission.manageUsers))
            _card(
              context,
              'الإدارة',
              Icons.admin_panel_settings,
              Colors.red,
              const AdminPage(),
            ),
        ],
      ),
    );
  }
}
