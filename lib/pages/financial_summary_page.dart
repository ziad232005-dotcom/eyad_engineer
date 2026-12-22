import 'package:flutter/material.dart';
import 'package:eyad_engineer/model/global_data.dart';
import 'package:eyad_engineer/services/api_service.dart';

class FinancialSummaryPage extends StatefulWidget {
  const FinancialSummaryPage({super.key});

  @override
  State<FinancialSummaryPage> createState() =>
      _FinancialSummaryPageState();
}

class _FinancialSummaryPageState extends State<FinancialSummaryPage> {

  List works = [];
  List payments = [];

DateTime? fromDate;
DateTime? toDate;

  @override
  void initState() {
    super.initState();
    loadData();

  }

    Future<void> pickDateRange() async {
  final picked = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
    initialDateRange: fromDate != null && toDate != null
        ? DateTimeRange(
            start: fromDate!,
            end: toDate!,
          )
        : null,
  );

  if (picked != null) {
    setState(() {
      fromDate = picked.start;
      toDate = picked.end;
    });
  }
}

  Future<void> loadData() async {
    works = await ApiService.getWorks();
    payments = await ApiService.getPayments();

    setState(() {});
  }

  // ================== العمال ==================

 double get workersTotal => works
    .where(
      (e) =>
          e["source"] == "عمال" &&
          inRange(e["date"]),
    )
    .fold(
      0.0,
      (s, e) => s + double.parse(e["total"].toString()),
    );

double get workersPaid => payments
    .where(
      (e) =>
          e["source"] == "عمال" &&
          inRange(e["date"]),
    )
    .fold(
      0.0,
      (s, e) => s + double.parse(e["amount"].toString()),
    );

double get workersRemaining =>
    workersTotal - workersPaid;

  // ================== الموردين ==================

  double get suppliersTotal => works
      .where((e) => e["source"] == "موردين" && inRange(e["date"]))
      .fold(
        0.0,
        (s, e) => s + double.parse(e["total"].toString()),
      );

  double get suppliersPaid => payments
      .where((e) => e["source"] == "موردين" && inRange(e["date"]))
      .fold(
        0.0,
        (s, e) => s + double.parse(e["amount"].toString()),
      );

  double get suppliersRemaining =>
      suppliersTotal - suppliersPaid;

  // ================== الشركات ==================

  double get companiesTotal => works
      .where((e) => e["source"] == "شركات" && inRange(e["date"]))
      .fold(
        0.0,
        (s, e) => s + double.parse(e["total"].toString()),
      );

  double get companiesPaid => payments
      .where((e) => e["source"] == "شركات" && inRange(e["date"]))
      .fold(
        0.0,
        (s, e) => s + double.parse(e["amount"].toString()),
      );

  double get companiesRemaining =>
      companiesTotal - companiesPaid;

  // ================== الإجمالي ==================

  double get grandTotal =>
      workersTotal + suppliersTotal ;
double get totalPaid =>
    workersPaid + suppliersPaid ;

double get totalRemaining =>
    workersRemaining + suppliersRemaining ;

double get totalProfit =>
    companiesRemaining - totalRemaining;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الملخص المالي"),
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        color: const Color(0xFF0B0F1A),
        child: ListView(
          children: [
          ElevatedButton.icon(
  onPressed: pickDateRange,
  icon: const Icon(Icons.date_range),
  label: Text(
    fromDate == null
        ? "اختر الفترة"
        : "${fromDate!.day}/${fromDate!.month}/${fromDate!.year}"
          "  ➜  "
          "${toDate!.day}/${toDate!.month}/${toDate!.year}",
  ),
),

const SizedBox(height: 10),

OutlinedButton.icon(
  onPressed: () {
    setState(() {
      fromDate = null;
      toDate = null;
    });
  },
  icon: const Icon(Icons.clear),
  label: const Text("عرض كل البيانات"),
),
const SizedBox(height: 20),
            

Row(
  children: [
    Expanded(
      child: _summaryBox(
        "إجمالي الشغل",
        grandTotal,
        Colors.blue,
        Icons.account_balance_wallet,
      ),
    ),
    const SizedBox(width: 10),
    Expanded(
      child: _summaryBox(
        "المدفوع",
        totalPaid,
        Colors.green,
        Icons.payments,
      ),
    ),
    const SizedBox(width: 10),
    Expanded(
      child:_summaryBox(
  "المتبقي",
  totalRemaining,
  Colors.red,
  Icons.warning,
),
    ),
  ],
),

const SizedBox(height: 25),

           _buildSectionCard(
  title: "👷 العمال",
  total: workersTotal,
  paid: workersPaid,
  remaining: workersRemaining,
  color: Colors.blue,
),

            const SizedBox(height: 20),

           _buildSectionCard(
  title: "🚚 الموردين",
  total: suppliersTotal,
  paid: suppliersPaid,
  remaining: suppliersRemaining,
  color: Colors.orange,
),

            const SizedBox(height: 25),
_buildSectionCard(
  title: "🏢 الشركات",
  total: companiesTotal,
  paid: companiesPaid,
  remaining: companiesRemaining,
  color: Colors.purple,
),

      _buildCard(
  "💵 إجمالي الربح",
  totalProfit,
  totalProfit >= 0 ? Colors.green : Colors.red,
  big: true,
),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    String title,
    double value,
    Color color, {
    bool big = false,
  }) {
    return Card(
      color: const Color(0xFF111827),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        trailing: Text(
          value.toStringAsFixed(2),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: big ? 22 : 18,
          ),
        ),
      ),
    );

  }
      Widget _summaryBox(
  String title,
  double value,
  Color color,
  IconData icon,
) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xff161B22),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: color.withOpacity(.3)),
    ),
    child: Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value.toStringAsFixed(0),
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
Widget _buildSectionCard({
  required String title,
  required double total,
  required double paid,
  required double remaining,
  required Color color,
}) {
  double percent = total == 0 ? 0 : paid / total;

  return Card(
    color: const Color(0xff161B22),
    margin: const EdgeInsets.only(bottom: 18),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          LinearProgressIndicator(
            value: percent,
            minHeight: 10,
            borderRadius: BorderRadius.circular(20),
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation(color),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _item("الإجمالي", total, Colors.blue),
              _item("المدفوع", paid, Colors.green),
              _item("المتبقي", remaining, Colors.red),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _item(
  String title,
  double value,
  Color color,
) {
  return Column(
    children: [
      Text(
        title,
        style: const TextStyle(
          color: Colors.white70,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        value.toStringAsFixed(0),
        style: TextStyle(
          color: color,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );
}
bool inRange(String date) {
  if (fromDate == null || toDate == null) return true;

  DateTime d = DateTime.parse(date);

  return !d.isBefore(fromDate!) &&
      !d.isAfter(toDate!);
}
}