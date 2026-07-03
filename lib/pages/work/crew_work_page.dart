import 'package:flutter/material.dart';
import 'package:eyad_engineer/model/cash_model.dart';
import 'package:eyad_engineer/model/global_data.dart';
import 'package:eyad_engineer/services/api_service.dart';
class CrewWorkPage extends StatefulWidget {
  final String title;
final String source;

  const CrewWorkPage({
    super.key,
    required this.title,
     required this.source,
  });

  @override
  State<CrewWorkPage> createState() => _CrewWorkPageState();
}
  class _CrewWorkPageState extends State<CrewWorkPage>
    with SingleTickerProviderStateMixin {

  final dakat = TextEditingController();
  final price = TextEditingController();
  final amount = TextEditingController();
  final admin = TextEditingController();

  final paid = TextEditingController();
  final paymentNote = TextEditingController();

  List<Map<String, dynamic>> rows = [];
  List<Map<String, dynamic>> payments = [];

  late TabController tab;


  double calc(String txt) {
    try {
      txt = txt.replaceAll(" ", "");

      if (txt.contains("+")) {
        return txt
            .split("+")
            .fold(0, (a, b) => a + (double.tryParse(b) ?? 0));
      }

      if (txt.contains("*")) {
        return txt
            .split("*")
            .fold(1, (a, b) => a * (double.tryParse(b) ?? 0));
      }

      return double.tryParse(txt) ?? 0;
    } catch (_) {
      return 0;
    }
  }

@override
void initState() {
  super.initState();
  tab = TabController(length: 3, vsync: this);
}

  void addRow() {
    double d = calc(dakat.text);
    double p = calc(price.text);
    double a = calc(amount.text);
    double ad = calc(admin.text);

    double total = d * p * a;
    double grandTotal = total + ad;

    setState(() {
      rows.add({
        "date": DateTime.now().toString().split(" ")[0],
        "dakat": d,
        "price": p,
        "amount": a,
        "admin": ad,
        "total": total,
        "grand": grandTotal,
      });
globalWorks.add({
  "source": "عمال",
  "name": widget.title,
  "total": grandTotal,
});
     
    });

    dakat.clear();
    price.clear();
    amount.clear();
    admin.clear();
  }
  void addPayment() {
  double p = double.tryParse(paid.text) ?? 0;

  setState(() {
    payments.add({
      "date": DateTime.now().toString().split(" ")[0],
      "amount": p,
      "note": paymentNote.text,
    });

     globalCashList.add(
      CashItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now().toString().split(" ")[0],
        source: widget.source, // 👈 أهم تعديل
        name: widget.title,
        amount: p,

        // 👇 أهم من أي حاجة
        type: widget.source == "شركات"
            ? "income"
            : "expense",

        note: paymentNote.text,
      ),
    );
  });

  paid.clear();
  paymentNote.clear();
}
double get totalAdmin =>
    rows.fold(0.0, (s, r) => s + r["admin"]);

double get totalGrand =>
    rows.fold(0.0, (s, r) => s + r["grand"]);

double get totalPaid =>
    payments.fold(0.0, (s, p) => s + p["amount"]);

double get remaining =>
    totalGrand - totalPaid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
  title: Text(widget.title),
  bottom: TabBar(
    controller: tab,
    tabs: const [
      Tab(text: "الشغل"),
      Tab(text: "المدفوعات"),
      Tab(text: "الملخص"),
    ],
  ),
),
   body: TabBarView(
  controller: tab,
  children: [

    // ================= الشغل =================
    Column(
      children: [

        TextField(
          controller: dakat,
          decoration: const InputDecoration(
            labelText: "عدد الدقات",
          ),
        ),

        TextField(
          controller: price,
          decoration: const InputDecoration(
            labelText: "سعر الدقة",
          ),
        ),

        TextField(
          controller: amount,
          decoration: const InputDecoration(
            labelText: "المبلغ",
          ),
        ),

        TextField(
          controller: admin,
          decoration: const InputDecoration(
            labelText: "الإدارة",
          ),
        ),

        ElevatedButton(
          onPressed: addRow,
          child: const Text("إضافة"),
        ),

        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text("التاريخ")),
                DataColumn(label: Text("عدد الدقات")),
                DataColumn(label: Text("سعر الدقة")),
                DataColumn(label: Text("المبلغ")),
                DataColumn(label: Text("الإدارة")),
                DataColumn(label: Text("الإجمالي")),
                DataColumn(label: Text("الإجمالي الكلي")),
              ],
              rows: rows.map((r) {
                return DataRow(
                  cells: [
                    DataCell(Text(r["date"].toString())),
                    DataCell(Text(r["dakat"].toString())),
                    DataCell(Text(r["price"].toString())),
                    DataCell(Text(r["amount"].toString())),
                    DataCell(Text(r["admin"].toString())),
                    DataCell(Text(r["total"].toString())),
                    DataCell(Text(r["grand"].toString())),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    ),
    
    // ================= المدفوعات =================
    Column(
      children: [

        TextField(
          controller: paid,
          decoration: const InputDecoration(
            labelText: "المبلغ",
          ),
        ),

        TextField(
          controller: paymentNote,
          decoration: const InputDecoration(
            labelText: "ملاحظات",
          ),
        ),

        ElevatedButton(
          onPressed: addPayment,
          child: const Text("تسجيل"),
        ),

        Expanded(
          child: SingleChildScrollView(
            child: Table(
              border: TableBorder.all(),
              children: [

                const TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text("التاريخ"),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text("المبلغ"),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text("الملاحظات"),
                    ),
                  ],
                ),

                ...payments.map(
                  (p) => TableRow(
                    children: [

                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          p["date"].toString(),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          p["amount"].toString(),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          p["note"].toString(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),

    // ================= الملخص =================
    SingleChildScrollView(
      child: Column(
        children: [

          Card(
            child: ListTile(
              title: const Text("إجمالي الإدارة"),
              trailing: Text(
                totalAdmin.toString(),
              ),
            ),
          ),

          Card(
            child: ListTile(
              title: const Text("إجمالي الحساب"),
              trailing: Text(
                totalGrand.toString(),
              ),
            ),
          ),

          Card(
            child: ListTile(
              title: const Text("المدفوع"),
              trailing: Text(
                totalPaid.toString(),
              ),
            ),
          ),

          Card(
            color: Colors.red,
            child: ListTile(
              title: const Text("المتبقي"),
              trailing: Text(
                remaining.toString(),
              ),
            ),
          ),
        ],
      ),
    ),
  ],
),
    );
  }
    }
    