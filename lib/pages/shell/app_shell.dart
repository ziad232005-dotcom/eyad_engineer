import 'package:flutter/material.dart';

import '../../security/permissions.dart';
import '../../services/auth_service.dart';
import '../../services/backup_service.dart';
import '../../services/site_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/dialogs.dart';
import '../auth/login_page.dart';
import '../home/dashboard_page.dart';
import 'sections.dart';
import 'sidebar.dart';

/// The signed-in app: the sidebar beside its own stack of pages.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Replaced when another site opens, so no page of the old one stays.
  var _pages = GlobalKey<NavigatorState>();
  // Bumped to reload the home figures after visiting other pages.
  final _homeRevision = ValueNotifier(0);
  late var _observer = _HomeObserver(_onHomeShown);

  String _selected = Sidebar.homeTitle;

  @override
  void initState() {
    super.initState();
    SiteService.current.addListener(_onSiteOpened);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) guard(context, SiteService.load);
    });
  }

  @override
  void dispose() {
    SiteService.current.removeListener(_onSiteOpened);
    _homeRevision.dispose();
    super.dispose();
  }

  void _onSiteOpened() => setState(() {
    _pages = GlobalKey<NavigatorState>();
    _observer = _HomeObserver(_onHomeShown);
    _selected = Sidebar.homeTitle;
  });

  void _onHomeShown() {
    _homeRevision.value++;
    setState(() => _selected = Sidebar.homeTitle);
  }

  /// Opens [section] directly above the home page, or home when null.
  void _open(AppSection? section) {
    final pages = _pages.currentState!;
    pages.popUntil((route) => route.isFirst);
    if (section == null) return;

    pages.push(MaterialPageRoute<void>(builder: section.builder));
    setState(() => _selected = section.title);
  }

  Future<void> _changePassword() async {
    final values = await showFormPage(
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
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Route<void> _homeRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => ValueListenableBuilder(
        valueListenable: _homeRevision,
        builder: (_, revision, _) => DashboardPage(
          key: ValueKey(revision),
          onOpenPayroll: () => _open(payrollSection),
          onOpenAttendance: () => _open(attendanceSection),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (Session.current == null) return const LoginPage();

    // Right-to-left, so the sidebar sits on the right.
    return Material(
      color: AppColors.background,
      child: Row(
        children: [
          Sidebar(
            selected: _selected,
            onSelect: _open,
            onChangePassword: _changePassword,
            onSignOut: _signOut,
          ),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(
            child: ClipRect(
              child: Navigator(
                key: _pages,
                observers: [_observer],
                onGenerateRoute: _homeRoute,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reports when a page is closed and the home page shows again.
class _HomeObserver extends NavigatorObserver {
  _HomeObserver(this.onHomeShown);

  final VoidCallback onHomeShown;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute?.isFirst ?? false) onHomeShown();
  }
}
