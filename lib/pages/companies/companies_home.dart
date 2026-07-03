/* ================= COMPANIES ================= */

class CompaniesHome extends StatefulWidget {
  const CompaniesHome({super.key});

  @override
  State<CompaniesHome> createState() => _CompaniesHomeState();
}
class _CompaniesHomeState extends State<CompaniesHome> {

  final TextEditingController newCompany =
      TextEditingController();
  List<String> companies = [];
  void addCompany() {
    if (newCompany.text.isEmpty) return;

    setState(() {
      companies.add(newCompany.text);
    });

    newCompany.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text("الشركات"),
        backgroundColor: Colors.orange,

        actions: [

          // زر الإضافة
          IconButton(
            icon: const Icon(Icons.add),

            onPressed: () {

              showDialog(
                context: context,

                builder: (_) => AlertDialog(
                  title: const Text("إضافة شركة"),

                  content: TextField(
                    controller: newCompany,

                    decoration: const InputDecoration(
                      hintText: "اكتب اسم الشركة",
                    ),
                  ),

                  actions: [

                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text("إلغاء"),
                    ),

                    ElevatedButton(
                      onPressed: () {

                        addCompany();

                        Navigator.pop(context);
                      },
                      child: const Text("إضافة"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),

      body: Container(
        width: double.infinity,
       color: const Color(0xFF0B0F1A),
    

        child: ListView.builder(
          padding: const EdgeInsets.all(16),

          itemCount: companies.length,

          itemBuilder: (context, index) {

            return Card(
              elevation: 5,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

              child: ListTile(

                leading: const Icon(
                  Icons.business,
                  color: Colors.orange,
                  size: 30,
                ),

                title: Text(
                  companies[index],

                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                trailing:
                    const Icon(Icons.arrow_forward_ios),

                onTap: () {

                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) => CompanyDetailsPage(
                        title: companies[index],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
class CompanyDetailsPage extends StatefulWidget {

  final String title;

  const CompanyDetailsPage({
    super.key,
    required this.title,
  });

  @override
  State<CompanyDetailsPage> createState() =>
      _CompanyDetailsPageState();
}

class _CompanyDetailsPageState
    extends State<CompanyDetailsPage>
    with SingleTickerProviderStateMixin {

  late TabController tab;

  final desc = TextEditingController();
  final qty = TextEditingController();
  final price = TextEditingController();
  final note = TextEditingController();

  final paid = TextEditingController();
  final paymentNote = TextEditingController();

  List<Map<String, dynamic>> works = [];
  List<Map<String, dynamic>> payments = [];

  @override
  void initState() {
    super.initState();

    tab = TabController(length: 3, vsync: this);
  }

  // إجمالي الكمية
  double get totalQty =>
      works.fold(0, (s, w) => s + w["qty"]);

  // إجمالي الحساب
  double get totalWork =>
      works.fold(0, (s, w) => s + w["total"]);

  // المدفوع
  double get totalPaid =>
      payments.fold(0, (s, p) => s + p["amount"]);

  // المتبقي
  double get remaining =>
      totalWork - totalPaid;

  // إضافة شغل
  void addWork() {

    double q = double.tryParse(qty.text) ?? 0;
    double p = double.tryParse(price.text) ?? 0;

    setState(() {

      works.add({

        "date":
            DateTime.now().toString().split(" ")[0],

        "desc": desc.text,

        "qty": q,

        "price": p,

        "total": q * p,

        "note": note.text,
      });
    });

    desc.clear();
    qty.clear();
    price.clear();
    note.clear();
  }

  // إضافة دفعة
  void addPayment() {

    double p = double.tryParse(paid.text) ?? 0;

    setState(() {

  payments.add({
    "date":
        DateTime.now().toString().split(" ")[0],
    "amount": p,
    "note": paymentNote.text,
  });

 if (widget.source != "شركات") {
  globalCashList.add(
    CashItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now().toString().split(" ")[0],
      source: widget.source,
      name: widget.title,
      amount: p,
      type: "expense",
      note: paymentNote.text,
    ),
  );
});

    paid.clear();
    paymentNote.clear();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(widget.title),

        backgroundColor: Colors.orange,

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

          /* ================= WORK ================= */

          Column(
            children: [

       
    TextField(
      controller: desc,
      decoration: const InputDecoration(labelText: "البيان"),
    ),

    TextField(
      controller: qty,
      decoration: const InputDecoration(labelText: "الكمية"),
    ),

    TextField(
      controller: price,
      decoration: const InputDecoration(labelText: "السعر"),
    ),

    TextField(
      controller: note,
      decoration: const InputDecoration(labelText: "ملاحظات"),
    ),

    ElevatedButton(
      onPressed: addWork,
      child: const Text("إضافة"),
    ),

    // ================== TABLE ==================
    Expanded(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: Table(
            border: TableBorder.all(color: Colors.grey),

            columnWidths: const {
              0: FixedColumnWidth(120),
              1: FixedColumnWidth(180),
              2: FixedColumnWidth(80),
              3: FixedColumnWidth(80),
              4: FixedColumnWidth(120),
              5: FixedColumnWidth(150),
            },

            children: [

              // HEADER
              const TableRow(
                decoration: BoxDecoration(color: Color(0xFFE3F2FD)),
                children: [
                  Padding(padding: EdgeInsets.all(8), child: Text("البيان")),
                  Padding(padding: EdgeInsets.all(8), child: Text("الكمية")),
                  Padding(padding: EdgeInsets.all(8), child: Text("السعر")),
                  Padding(padding: EdgeInsets.all(8), child: Text("الإجمالي")),
                  Padding(padding: EdgeInsets.all(8), child: Text("ملاحظات")),
                  Padding(padding: EdgeInsets.all(8), child: Text("تعديل")),
                ],
              ),

              // DATA
              ...works.map((w) => TableRow(
                children: [

                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(w["description"].toString()),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(w["qty"].toString()),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(w["price"].toString()),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      w["total"].toString(),
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(w["note"] ?? ""),
                  ),

                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        works.remove(w);
                           });
                    },
                  ),
                ],
              )),
            ],
          ),
        ),
      ),
    ),
  ],
),  
          /* ================= PAYMENTS ================= */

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
    scrollDirection: Axis.horizontal,
    child: SingleChildScrollView(
      child: Table(
        border: TableBorder.all(color: Colors.grey.shade400),

        columnWidths: const {
          0: FixedColumnWidth(120),
          1: FixedColumnWidth(120),
          2: FixedColumnWidth(200),
          3: FixedColumnWidth(80),
        },

        children: [

          const TableRow(
            decoration: BoxDecoration(color: Color(0xFFE8F5E9)),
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
              Padding(
                padding: EdgeInsets.all(8),
                child: Text("حذف"),
              ),
            ],
          ),

          ...payments.map((p) => TableRow(
            children: [

              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(p["date"].toString()),
              ),

              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  p["amount"].toString(),
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(p["note"] ?? ""),
              ),

              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  setState(() {
                    payments.remove(p);
                  });
                },
              ),
            ],
          )),

        ],
      ),
    ),
  ),
),

            ],
          ),

          /* ================= SUMMARY ================= */

          SingleChildScrollView(

            child: Column(

              children: [

                const SizedBox(height: 15),

                summaryCard(
                  "إجمالي الكميات",
                  totalQty.toString(),
                  Colors.orange,
                ),

                summaryCard(
                  "إجمالي الحساب",
                  totalWork.toString(),
                  Colors.blue,
                ),

                summaryCard(
                  "المدفوع",
                  totalPaid.toString(),
                  Colors.green,
                ),

                summaryCard(
                  "المتبقي",
                  remaining.toString(),
                  Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryCard(
    String title,
    String value,
    Color color,
  ) {

    return Card(

      margin: const EdgeInsets.all(10),

      child: ListTile(

        leading: CircleAvatar(
          backgroundColor: color,
        ),

        title: Text(title),

        trailing: Text(

          value,

          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}