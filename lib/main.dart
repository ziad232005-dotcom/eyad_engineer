import 'package:flutter/material.dart';

import 'pages/auth/login_page.dart';
import 'theme/app_theme.dart';
import 'widgets/idle_lock.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: IdleLock(navigator: _navigator, child: child!),
      ),
      home: const LoginPage(),
    );
  }
}
