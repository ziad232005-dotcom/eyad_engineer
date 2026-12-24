import 'package:flutter/material.dart';

import '../people/source.dart';
import 'account_page.dart';

/// A name that opens its account.
class AccountLink extends StatelessWidget {
  const AccountLink({
    super.key,
    required this.name,
    required this.source,
    required this.onClosed,
  });

  final String name;
  final Source source;
  final VoidCallback onClosed;

  Future<void> _open(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AccountPage(name: name, source: source),
      ),
    );
    if (context.mounted) onClosed();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(onPressed: () => _open(context), child: Text(name)),
    );
  }
}
