import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/backup_service.dart';
import '../../theme/app_colors.dart';
import '../shell/app_shell.dart';
import 'login_brand.dart';

/// Sign-in screen. On first run it creates the manager account instead.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  bool? _firstRun;
  bool _busy = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _checkFirstRun();
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _checkFirstRun() async {
    try {
      final hasUsers = await AuthService.hasUsers();
      if (mounted) setState(() => _firstRun = !hasUsers);
    } catch (error) {
      if (mounted) setState(() => _error = 'تعذر فتح قاعدة البيانات: $error');
    }
  }

  Future<void> _submit() async {
    if (_busy || _firstRun == null) return;
    setState(() {
      _busy = true;
      _error = '';
    });

    try {
      if (_firstRun!) {
        if (_password.text != _confirmation.text) {
          throw const AuthError('كلمتين المرور مش زي بعض');
        }
        await AuthService.createFirstManager(_username.text, _password.text);
      }
      await AuthService.signIn(_username.text, _password.text);
      await BackupService.runAutomatic();

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AppShell()),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = '$error';
        });
      }
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }

  Widget _form(bool firstRun) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            firstRun ? 'إنشاء حساب المدير' : 'تسجيل الدخول',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _field(_username, 'اسم المستخدم', Icons.person),
          _field(_password, 'كلمة المرور', Icons.lock, obscure: true),
          if (firstRun)
            _field(
              _confirmation,
              'تأكيد كلمة المرور',
              Icons.lock_outline,
              obscure: true,
            ),
          if (_error.isNotEmpty)
            Text(_error, style: const TextStyle(color: AppColors.negative)),
          const SizedBox(height: 15),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _busy || _firstRun == null ? null : _submit,
              child: _busy
                  ? const CircularProgressIndicator()
                  : Text(firstRun ? 'إنشاء الحساب' : 'دخول'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstRun = _firstRun ?? false;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 800;
          final form = Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  if (!wide) ...const [
                    LoginBrand(logoSize: 160),
                    SizedBox(height: 25),
                  ],
                  _form(firstRun),
                ],
              ),
            ),
          );
          if (!wide) return form;

          // Right-to-left: the form is on the right, the brand on the left.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: form),
              const Expanded(
                child: ColoredBox(
                  color: AppColors.surface,
                  child: LoginBrand(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
