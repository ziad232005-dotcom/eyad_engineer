import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../admin/admin_page.dart';
import '../attendance_page.dart';
import '../cash/cash_box_page.dart';
import '../dues_page.dart';
import '../expenses_page.dart';
import '../financial_summary_page.dart';
import '../materials_page.dart';
import '../payroll/payroll_page.dart';
import '../people/categories_page.dart';
import '../people/people_page.dart';
import '../people/source.dart';
import '../projects_page.dart';

/// One destination in the sidebar.
class AppSection {
  const AppSection(this.title, this.icon, this.builder, {this.permission});

  final String title;
  final IconData icon;
  final WidgetBuilder builder;

  /// Who may see it. Null means everyone.
  final Permission? permission;

  bool get isAllowed => permission == null || Session.can(permission!);
}

class SectionGroup {
  const SectionGroup(this.title, this.sections);

  final String title;
  final List<AppSection> sections;
}

final payrollSection = AppSection(
  'كشف المستحقات',
  Icons.table_chart,
  (_) => const PayrollPage(),
  permission: Permission.viewFinance,
);

final attendanceSection = AppSection(
  'يومية العمال',
  Icons.how_to_reg,
  (_) => const AttendancePage(),
);

/// Every destination besides the home page, in sidebar order.
final sectionGroups = <SectionGroup>[
  SectionGroup('الناس', [
    AppSection(
      'العمال',
      Icons.engineering,
      (_) => const CategoriesPage(source: Source.workers),
    ),
    AppSection(
      'الموردين',
      Icons.store,
      (_) => const CategoriesPage(source: Source.suppliers),
    ),
    AppSection(
      'الشركات',
      Icons.business,
      (_) => const PeoplePage(source: Source.companies),
      permission: Permission.viewCompanies,
    ),
  ]),
  SectionGroup('الشغل', [
    attendanceSection,
    AppSection(
      'المشاريع',
      Icons.apartment,
      (_) => const ProjectsPage(),
      permission: Permission.viewFinance,
    ),
    AppSection('مخزن الخامات', Icons.inventory, (_) => const MaterialsPage()),
  ]),
  SectionGroup('الفلوس', [
    payrollSection,
    AppSection(
      'المتأخرات',
      Icons.schedule,
      (_) => const DuesPage(),
      permission: Permission.viewFinance,
    ),
    AppSection(
      'المصروفات العامة',
      Icons.receipt_long,
      (_) => const ExpensesPage(),
      permission: Permission.viewFinance,
    ),
    AppSection(
      'الخزنة',
      Icons.account_balance_wallet,
      (_) => const CashBoxPage(),
      permission: Permission.viewFinance,
    ),
    AppSection(
      'الملخص المالي',
      Icons.pie_chart,
      (_) => const FinancialSummaryPage(),
      permission: Permission.viewFinance,
    ),
  ]),
  SectionGroup('النظام', [
    AppSection(
      'الإدارة',
      Icons.admin_panel_settings,
      (_) => const AdminPage(),
      permission: Permission.manageUsers,
    ),
  ]),
];
