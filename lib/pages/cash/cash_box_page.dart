import 'package:flutter/material.dart';
import 'package:eyad_engineer/model/cash_model.dart';
import 'package:eyad_engineer/model/global_data.dart';
import 'package:eyad_engineer/services/api_service.dart';
class CashBoxPage extends StatefulWidget {
  const CashBoxPage({super.key});

  @override
  State<CashBoxPage> createState() => _CashBoxPageState();
}

class _CashBoxPageState extends State<CashBoxPage> {
List<Map<String, dynamic>> cashList = [];

@override
void initState() {
  super.initState();
  loadCash();
}

Future<void> loadCash() async {
  final data = await ApiService.getCash();

  cashList = List<Map<String, dynamic>>.from(
    data.where(
      (e) =>
          e["amount"].toString() != "0" &&
          e["date"].toString() != "0000-00-00" &&
          e["name"].toString().isNotEmpty,
    ),
  );

  setState(() {});
}

  String filter = "الكل";

  // Companies are clients, so their payments are money coming in.
  static bool isIncome(Map<String, dynamic> item) => item["source"] == "شركات";

  double _sum({required bool income}) => filteredList
      .where((item) => isIncome(item) == income)
      .fold(0.0, (sum, item) => sum + double.parse(item["amount"].toString()));

List<Map<String, dynamic>> get filteredList {
    if (filter == "الكل") return cashList;
  return cashList.where((e) => e["source"] == filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الخزنة"),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                FilterChip(
                  label: const Text("الكل"),
                  selected: filter == "الكل",
                  onSelected: (_) {
                    setState(() => filter = "الكل");
                  },
                ),
                const SizedBox(width: 10),
                FilterChip(
                  label: const Text("عمال"),
                  selected: filter == "عمال",
                  onSelected: (_) {
                    setState(() => filter = "عمال");
                  },
                ),
                const SizedBox(width: 10),
                FilterChip(
                  label: const Text("شركات"),
                  selected: filter == "شركات",
                  onSelected: (_) {
                    setState(() => filter = "شركات");
                  },
                ),
                const SizedBox(width: 10),
                FilterChip(
                  label: const Text("موردين"),
                  selected: filter == "موردين",
                  onSelected: (_) {
                    setState(() => filter = "موردين");
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              children: [
                _box("إجمالي المقبوضات", _sum(income: true), Colors.green),
                _box("إجمالي المصروفات", _sum(income: false), Colors.red),
                _box(
                  "الرصيد",
                  _sum(income: true) - _sum(income: false),
                  Colors.amber,
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: Table(
                  border: TableBorder.all(color: Colors.grey),
                  columnWidths: const {
                    0: FixedColumnWidth(120),
                    1: FixedColumnWidth(120),
                    2: FixedColumnWidth(120),
                    3: FixedColumnWidth(120),
                    4: FixedColumnWidth(200),
                  },
                  children: [
                    const TableRow(
                      decoration: BoxDecoration(
                        color: Colors.green,
                      ),
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("التاريخ"),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("المصدر"),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("الاسم"),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("المبلغ"),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8),
                          child: Text("ملاحظات"),
                        ),
                      ],
                    ),

...filteredList.map(
  (e) => TableRow(
    children: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(e["date"].toString()),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(e["source"].toString()),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(e["name"].toString()),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          e["amount"].toString(),
          style: TextStyle(
            color: isIncome(e) ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(e["note"].toString()),
      ),
    ],
  ),
),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(
    String title,
    double value,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title),
            const SizedBox(height: 5),
            Text(
              value.toStringAsFixed(2),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}