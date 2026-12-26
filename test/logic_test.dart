import 'package:eyad_engineer/security/password_hasher.dart';
import 'package:eyad_engineer/security/permissions.dart';
import 'package:eyad_engineer/utils/crew.dart';
import 'package:eyad_engineer/utils/dashboard_stats.dart';
import 'package:eyad_engineer/utils/format.dart';
import 'package:eyad_engineer/utils/due_dates.dart';
import 'package:eyad_engineer/utils/date_range.dart';
import 'package:eyad_engineer/utils/dues.dart';
import 'package:eyad_engineer/utils/import_data.dart';
import 'package:eyad_engineer/utils/mason.dart';
import 'package:eyad_engineer/utils/mix.dart';
import 'package:eyad_engineer/utils/monthly_totals.dart';
import 'package:eyad_engineer/utils/parse_number.dart';
import 'package:eyad_engineer/utils/payroll.dart';
import 'package:eyad_engineer/utils/retention.dart';
import 'package:eyad_engineer/utils/stock.dart';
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

  test('numbers are grouped in thousands', () {
    expect(formatNumber(26500), '26,500');
    expect(formatNumber(-1234567.5), '-1,234,567.50');
    expect(formatNumber(500), '500');
    expect(formatQuantity(9.378), '9.378');
    expect(parsePositiveNumber('26,500'), 26500);
    expect(parsePositiveNumber('12,5'), null);
  });

  test('old crew notes become columns again', () {
    final columns = crewColumnsFromNote('6.85 ألف × 36 × 170 + إدارة 3000')!;
    expect(columns['qty'], 6.85);
    expect(columns['admin_fee'], 3000);
    expect(crewColumnsFromNote('سلفه'), null);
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

  test('home page totals', () {
    final works = [
      {'name': 'worker', 'source': 'w', 'total': 50.0, 'date': '2026-12-01'},
      {'name': 'worker', 'source': 'w', 'total': 10.0, 'date': '2026-12-02'},
      {'name': 'old', 'source': 'w', 'total': 5.0, 'date': '2026-11-02'},
      {'name': 'company', 'source': 'c', 'total': 200.0, 'date': '2026-12-03'},
    ];
    final stats = MoneyStats.from(
      works: works,
      payments: [
        {'name': 'company', 'source': 'c', 'amount': 100.0},
        {'name': 'worker', 'source': 'w', 'amount': 20.0},
      ],
      expenses: [
        {'amount': 30.0},
      ],
      companySource: 'c',
    );

    expect(stats.cashBalance, 50);
    expect(stats.weOwe, 45);
    expect(stats.owedToUs, 100);
    expect(activePeople(works, source: 'w', month: DateTime(2026, 12)), 1);
  });

  test('stock is incoming minus outgoing', () {
    final stocks = stockBalances([
      {'name': 'cement', 'unit': 't', 'qty': 10.0, 'incoming': 1},
      {'name': 'cement', 'unit': 't', 'qty': 4.0, 'incoming': 0},
    ]);

    expect(stocks.first.qty, 6);
  });

  test('payment dates arrive', () {
    expect(isDue('2026-12-23', '2026-12-24'), true);
    expect(isDue('2026-12-25', '2026-12-24'), false);
    expect(isDue('', '2026-12-24'), false);
  });

  test('monthly totals split income and spending', () {
    final months = monthlyTotals(
      payments: [
        {'source': 'c', 'amount': 100.0, 'date': '2026-12-02'},
        {'source': 'w', 'amount': 40.0, 'date': '2026-11-02'},
      ],
      expenses: [
        {'amount': 5.0, 'date': '2026-12-03'},
      ],
      companySource: 'c',
      now: DateTime(2026, 12, 24),
    );

    expect(months.length, 6);
    expect(months.last.received, 100);
    expect(months.last.spent, 5);
    expect(months[4].spent, 40);
  });

  test('payroll lists only who is still owed, with a grand total', () {
    final lines = buildPayroll(
      works: [
        {'name': 'b', 'source': 'w', 'total': 100.0},
        {'name': 'paid', 'source': 'w', 'total': 50.0},
        {'name': 'company', 'source': 'c', 'total': 900.0},
      ],
      openings: [
        {'name': 'a', 'source': 's', 'total': 20.0},
      ],
      payments: [
        {'name': 'b', 'source': 'w', 'amount': 30.0},
        {'name': 'paid', 'source': 'w', 'amount': 50.0},
      ],
      sources: ['w', 's'],
    );

    expect(lines.length, 2);
    expect(lines.first.name, 'b');
    expect(lines.first.remaining, 70);
    expect(payrollRows(lines).last[2], '90');
  });

  test('retention is owed but not due yet', () {
    final lines = buildPayroll(
      works: [
        {'name': 'a', 'source': 'w', 'total': 1000.0, 'retention': 100.0},
      ],
      openings: [],
      payments: [
        {'name': 'a', 'source': 'w', 'amount': 500.0},
      ],
      sources: ['w'],
    );

    expect(lines.single.remaining, 400);
    expect(payrollHeaders(lines)[3], 'ضمان أعمال');
    expect(payrollRows(lines).first[3], '100');
    final dues = calculateDues(
      [
        {'name': 'a', 'source': 'w', 'total': 1000.0, 'retention': 100.0},
      ],
      [
        {'name': 'a', 'source': 'w', 'amount': 500.0},
      ],
      companySource: 'c',
    );
    expect(dues.single.amount, 400);
    expect(retentionAmount(41000, 30), 12300);
    expect(retentionPercent({'retention': 12300.0, 'total': 41000.0}), '30');
    expect(retentionFromNote('الاخضر - ضمان أعمال 3800')!['note'], 'الاخضر');
    expect(retentionFromNote('سلفه'), null);
  });

  test('only arrived due dates are listed, oldest first', () {
    const dues = [
      Due('late', 'w', 10, owedToUs: false),
      Due('later', 'w', 20, owedToUs: false),
      Due('older', 'w', 30, owedToUs: false),
    ];
    final accounts = [
      {'name': 'late', 'source': 'w', 'due_date': '2026-03-05'},
      {'name': 'later', 'source': 'w', 'due_date': '2026-04-01'},
      {'name': 'older', 'source': 'w', 'due_date': '2026-03-01'},
      {'name': 'settled', 'source': 'w', 'due_date': '2026-03-01'},
    ];

    final arrived = arrivedDueDates(accounts, dues, '2026-03-10');

    expect(arrived.length, 2);
    expect(arrived.first.due.name, 'older');
    expect(arrived.last.date, '2026-03-05');
  });

  test('import files are read, and bad ones are refused', () {
    String file(double amount) =>
        '{"format":"eyad-import","version":1,"people":[{"name":"a",'
        '"source":"w","category":"c","opening_balance":10,'
        '"works":[{"date":"2026-01-01","description":"d","qty":2,"price":50,'
        '"total":100,"note":""}],'
        '"payments":[{"date":"2026-01-02","amount":$amount,"note":""}]}]}';

    final people = parseImportFile(file(30), sources: {'w'});

    expect(people.single.balance, 80);
    expect(
      () => parseImportFile(file(-1), sources: {'w'}),
      throwsA(isA<FormatException>()),
    );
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

  test('a supplier delivery of a material goes into the store', () {
    final work = {'name': 'حسين سن', 'qty': 65.0};
    final entry = stockEntry(
      category: 'السن',
      work: work,
      workId: 7,
      date: '2026-12-26',
    );

    expect(entry?['name'], 'السن');
    expect(entry?['unit'], 'متر مكعب');
    expect(entry?['qty'], 65.0);
    expect(entry?['work_id'], 7);
    final service = stockEntry(
      category: 'اللودر',
      work: work,
      workId: 8,
      date: '',
    );
    expect(service, null);
  });

  test('a sheet deduction is not money paid', () {
    final payments = [
      {'amount': 100.0, 'note': '', 'blank': 'date', 'date': '2026-01-01'},
      {
        'amount': 1750.0,
        'note': 'خصم 1750 مكتوب في معادلة الرصيد في الشيت',
        'date': '2026-01-01',
      },
    ];

    expect(sheetDeductions(payments), 1750.0);
    final rows = masonPaymentRows(payments);
    expect(rows.length, 1);
    expect(rows.first['date'], '');
  });

  test('what the sheet left empty stays empty', () {
    final row = masonWorkRows([
      {'date': '2026-01-01', 'qty': 1.0, 'price': 800.0, 'blank': 'qty,price'},
    ]).first;

    expect(row['qty'], '');
    expect(row['price'], '');
    expect(row['date'], '2026-01-01');
  });

  test('the material that runs out first decides the bricks', () {
    const stocks = [
      Stock('السن', 'متر مكعب', 30),
      Stock('الرمل', 'متر مكعب', 10),
    ];

    expect(bricksFrom(stocks, {'السن': 1.5, 'الرمل': 1}), 10);
    expect(bricksFrom(stocks, {}), null);
  });
}
