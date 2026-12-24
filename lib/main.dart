import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'pages/auth/login_page.dart';
import 'security/permissions.dart';
import 'services/backup_service.dart';
import 'theme/app_theme.dart';
import 'widgets/idle_lock.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Takes a backup when the window is closed, then lets the app exit.
  AppLifecycleListener(
    onExitRequested: () async {
      if (Session.current != null) await BackupService.runAutomatic();
      return AppExitResponse.exit;
    },
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigator,
      theme: buildAppTheme(),
      // The Arabic locale also makes the whole app right-to-left.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) =>
          IdleLock(navigator: _navigator, child: child!),
      home: const LoginPage(),
    );
  }
}
