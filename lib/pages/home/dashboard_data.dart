import '../../security/permissions.dart';
import '../../services/data_service.dart';
import '../../utils/dashboard_stats.dart';
import '../../utils/due_dates.dart';
import '../../utils/dues.dart';
import '../../utils/format.dart';
import '../people/source.dart';

/// Everything the home page shows. Figures a role may not see stay empty.
class DashboardData {
  const DashboardData({
    required this.workers,
    required this.activeWorkers,
    required this.suppliers,
    this.companies,
    this.projects,
    this.money,
    this.dueDates = const [],
  });

  final int workers;
  final int activeWorkers;
  final int suppliers;
  final int? companies;
  final int? projects;
  final MoneyStats? money;
  final List<DueDate> dueDates;

  static Future<DashboardData> load() async {
    final workers = await DataService.getWorkers();
    final suppliers = await DataService.getSuppliers();
    final works = await DataService.getWorks();
    final companies = Session.can(Permission.viewCompanies)
        ? (await DataService.getCompanies()).length
        : null;

    final activeWorkers = activePeople(
      works,
      source: Source.workers.label,
      month: DateTime.now(),
    );

    if (!Session.can(Permission.viewFinance)) {
      return DashboardData(
        workers: workers.length,
        activeWorkers: activeWorkers,
        suppliers: suppliers.length,
        companies: companies,
      );
    }

    final accounts = await DataService.getAccounts();
    final payments = await DataService.getPayments();
    final dues = calculateDues(
      [...works, ...accounts],
      payments,
      companySource: Source.companies.label,
    );

    return DashboardData(
      workers: workers.length,
      activeWorkers: activeWorkers,
      suppliers: suppliers.length,
      companies: companies,
      projects: (await DataService.getProjects()).length,
      money: MoneyStats.from(
        works: works,
        openings: accounts,
        payments: payments,
        expenses: await DataService.getExpenses(),
        companySource: Source.companies.label,
      ),
      dueDates: arrivedDueDates(accounts, dues, today()),
    );
  }
}
