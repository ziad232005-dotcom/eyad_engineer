import 'package:eyad_engineer/security/password_hasher.dart';
import 'package:eyad_engineer/security/permissions.dart';
import 'package:eyad_engineer/utils/date_range.dart';
import 'package:eyad_engineer/utils/dues.dart';
import 'package:eyad_engineer/utils/parse_number.dart';
import 'package:eyad_engineer/utils/whatsapp_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('passwords are salted and verified', () async {
    final first = await PasswordHasher.hash('secret-123');
    final second = await PasswordHasher.hash('secret-123');

    expect(first == second, false);
    expect(await PasswordHasher.verify('secret-123', first), true);
    expect(await PasswordHasher.verify('secret-124', first), false);
  });

  test('roles are limited', () {
    expect(Role.manager.can(Permission.manageUsers), true);
    expect(Role.accountant.can(Permission.deleteRecords), false);
    expect(Role.supervisor.can(Permission.recordPayments), false);
  });

  test('numbers accept Arabic digits and reject bad input', () {
    expect(parsePositiveNumber('١٢٫٥'), 12.5);
    expect(parsePositiveNumber('-1'), null);
    expect(parsePositiveNumber('abc'), null);
  });

  test('phone numbers become international', () {
    expect(whatsAppNumber('010 1234 5678'), '201012345678');
    expect(whatsAppNumber('+201012345678'), '201012345678');
    expect(whatsAppNumber('٠١٠١٢٣٤٥٦٧٨'), '201012345678');
    expect(whatsAppNumber('12345'), null);
    expect(whatsAppNumber('abc'), null);
  });

  test('date range includes both ends', () {
    final day = DateTime(2026, 12, 23);

    expect(isInRange('2026-12-23', day, day), true);
    expect(isInRange('2026-12-24', day, day), false);
    expect(isInRange('2026-12-24', null, null), true);
  });

  test('dues follow who owes whom', () {
    final dues = calculateDues(
      [
        {'name': 'company', 'source': 'c', 'total': 100.0},
        {'name': 'worker', 'source': 'w', 'total': 50.0},
      ],
      [
        {'name': 'company', 'source': 'c', 'amount': 30.0},
      ],
      companySource: 'c',
    );

    expect(dues.first.amount, 70);
    expect(dues.first.owedToUs, true);
    expect(dues.last.owedToUs, false);
  });
}
