import 'package:flutter/material.dart';
import 'package:eyad_engineer/model/cash_model.dart';
import 'package:eyad_engineer/pages/cash/cash_box_page.dart';
import 'package:eyad_engineer/model/global_data.dart';
import 'package:eyad_engineer/widgets/app_card.dart';
import 'pages/dashboard_page.dart';
import 'package:eyad_engineer/pages/work/crew_work_page.dart';
import 'package:eyad_engineer/theme/app_colors.dart';
import 'package:eyad_engineer/pages/financial_summary_page.dart';
import 'package:eyad_engineer/services/api_service.dart';
import 'package:eyad_engineer/utils/parse_number.dart';
import 'package:eyad_engineer/widgets/dialogs.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
void main() {
runApp(const MyApp());
}

/* ================= USERS ================= */

Map<String, Map<String, String>> users = {

"amr": {"password": "1234", "role": "مدير"},
"ziad": {"password": "1234", "role": "محاسب"},
"ahmed": {"password": "1234", "role": "مشرف"},
};

/* ================= APP ================= */

class MyApp extends StatelessWidget {
const MyApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
theme: ThemeData(
brightness: Brightness.dark,

scaffoldBackgroundColor: AppColors.bg,

appBarTheme: const AppBarTheme(
backgroundColor: AppColors.bg,
foregroundColor: Colors.white,
iconTheme: IconThemeData(color: Colors.white),
titleTextStyle: TextStyle(
color: Colors.white,
fontSize: 20,
fontWeight: FontWeight.bold,
),
),

textTheme: const TextTheme(
displayLarge: TextStyle(color: Colors.white, fontSize: 32),
displayMedium: TextStyle(color: Colors.white, fontSize: 28),
displaySmall: TextStyle(color: Colors.white, fontSize: 24),

headlineLarge: TextStyle(color: Colors.white, fontSize: 26),
headlineMedium: TextStyle(color: Colors.white, fontSize: 24),
headlineSmall: TextStyle(color: Colors.white, fontSize: 22),

titleLarge: TextStyle(color: Colors.white, fontSize: 26),
titleMedium: TextStyle(color: Colors.white, fontSize: 22),
titleSmall: TextStyle(color: Colors.white, fontSize: 20),

bodyLarge: TextStyle(color: Colors.white, fontSize: 18),
bodyMedium: TextStyle(color: Colors.white, fontSize: 18),
bodySmall: TextStyle(color: Colors.white, fontSize: 16),

labelLarge: TextStyle(color: Colors.white, fontSize: 22),
labelMedium: TextStyle(color: Colors.white, fontSize: 20),
labelSmall: TextStyle(color: Colors.white, fontSize: 18),
),

iconTheme: const IconThemeData(
color: Colors.white,
),

listTileTheme: const ListTileThemeData(
textColor: Colors.white,
iconColor: Colors.white,
),

dividerColor: Colors.white24,

inputDecorationTheme: InputDecorationTheme(
filled: true,
fillColor: const Color(0xFF111827),

labelStyle: const TextStyle(
color: Colors.white,
),

hintStyle: const TextStyle(
color: Colors.white70,
),

prefixIconColor: Colors.white,
suffixIconColor: Colors.white,

enabledBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(15),
borderSide: const BorderSide(
color: Colors.white24,
),
),

focusedBorder: OutlineInputBorder(
borderRadius: BorderRadius.circular(15),
borderSide: const BorderSide(
color: Color(0xFFD4A017),
width: 2,
),
),

border: OutlineInputBorder(
borderRadius: BorderRadius.circular(15),
),

),

cardTheme: CardThemeData(
color: const Color(0x1AFFFFFF),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(15),
),
),

elevatedButtonTheme: ElevatedButtonThemeData(
style: ElevatedButton.styleFrom(
foregroundColor: Colors.white,
textStyle: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
),
),
),

dialogTheme: const DialogThemeData(
backgroundColor: Color(0xFF111827),
titleTextStyle: TextStyle(
color: Colors.white,
fontSize: 20,
fontWeight: FontWeight.bold,
),
contentTextStyle: TextStyle(
color: Colors.white,
),

),
),

home: LoginPage(),
);
}
}
/* ================= LOGIN ================= */
class LoginPage extends StatefulWidget {
const LoginPage({super.key});

@override
State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
final user = TextEditingController();
final pass = TextEditingController();
String error = "";

void login() {
if (users.containsKey(user.text) &&
users[user.text]!["password"] == pass.text) {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) =>
HomePage(role: users[user.text]!["role"]!),
),
);
} else {
setState(() => error = "❌ خطأ في البيانات");
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("Eyad Engineer"),
),
body: Container(
width: double.infinity,
decoration: const BoxDecoration(
gradient: LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [
Color(0xFF0B0F1A),
Color(0xFF111827),
],
),
),
child: Center(
child: SingleChildScrollView(
child: Padding(
padding: const EdgeInsets.all(25),
child: ConstrainedBox(
constraints: const BoxConstraints(
maxWidth: 420,
),
child: Card(
elevation: 8,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(20),
),
child: Padding(
padding: const EdgeInsets.all(25),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Image.asset(
"assets/image.png",
height: 220,
),
const SizedBox(height: 15),
const Text(
"شركة إياد للمقاولات",
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
color: Color(0xFFD6B25E),
),
),
const SizedBox(height: 30),
TextField(
controller: user,
style: const TextStyle(
color: Colors.white,
),
cursorColor: Colors.white,
decoration: InputDecoration(
hintText: "اسم المستخدم",
hintStyle: const TextStyle(
color: Colors.white70,
),
prefixIcon: const Icon(
Icons.person,
color: Colors.white70,
),
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(15),
),
),
),
const SizedBox(height: 15),
TextField(
controller: pass,
obscureText: true,
style: const TextStyle(
color: Colors.white,
),
cursorColor: Colors.white,
decoration: InputDecoration(
hintText: "كلمة المرور",
hintStyle: const TextStyle(
color: Colors.white70,
),
prefixIcon: const Icon(
Icons.lock,
color: Colors.white70,
),
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(15),
),
),
),
const SizedBox(height: 10),
if (error.isNotEmpty)
Text(
error,
style: const TextStyle(
color: Colors.red,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 20),
SizedBox(
width: double.infinity,
height: 55,
child: ElevatedButton(
onPressed: login,
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFFD4A017),
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(15),
),
),
child: const Text(
"تسجيل الدخول",
style: TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),
),
),
],
),
),
),
),
),
),
),
),
);
}
}

/* ================= HOME =================*/

class HomePage extends StatelessWidget {
final String role;

const HomePage({super.key, required this.role});

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text("Dashboard - $role"),
backgroundColor: Colors.transparent,
elevation: 0,
),

body: Stack(
children: [


  Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color(0xFF0B0F1A),
          Color(0xFF111827),
          Color(0xFF000000),
        ],
      ),
    ),
  ),

  SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [

        const Icon(Icons.account_circle,
            size: 120, color: Colors.white),

        const SizedBox(height: 20),

        Text(
          "Welcome $role",
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 30),

        AppCard(
          title: "العمال",
          icon: Icons.engineering,
          iconColor: Colors.blue,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const WorkersHome(),
              ),
            );
          },
        ),

        const SizedBox(height: 15),

        AppCard(
          title: "الموردين",
          icon: Icons.store,
          iconColor: Colors.green,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SuppliersHome(),
              ),
            );
          },
        ),

        const SizedBox(height: 15),

        AppCard(
          title: "الشركات",
          icon: Icons.business,
          iconColor: Colors.orange,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CompaniesHome(),
              ),
            );
          },
        ),

        const SizedBox(height: 15),

        AppCard(
          title: "الخزنة",
          icon: Icons.account_balance_wallet,
          iconColor: Colors.grey,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CashBoxPage(),
              ),
            );
          },
        ),
         const SizedBox(height: 15),
        AppCard(


title: "الملخص المالي",
icon: Icons.pie_chart,
iconColor: Colors.purple,
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => const FinancialSummaryPage(),
),
);
},
),
],
),
),
],
),
);
}
}
class WorkersHome extends StatefulWidget {
const WorkersHome({super.key});

@override
State<WorkersHome> createState() => _WorkersHomeState();
}

class _WorkersHomeState extends State<WorkersHome> {
final TextEditingController newWorker = TextEditingController();

List<String> workerTypes = [];

@override
void initState() {
  super.initState();
  loadTypes();
}

Future<void> loadTypes() async {
  final types = await ApiService.getCategories("عمال");
  if (mounted) setState(() => workerTypes = types);
}

Future<void> addWorker() async {
  final name = newWorker.text.trim();
  if (name.isEmpty) return;

  newWorker.clear();
  await ApiService.addCategory("عمال", name);
  await loadTypes();
}

Future<void> deleteWorker(int index) async {
  if (!await confirmDelete(context)) return;

  await ApiService.deleteCategory("عمال", workerTypes[index]);
  await loadTypes();
}

Widget workerCard(String name, int index) {
return Card(
color: const Color(0xFF111827),
elevation: 5,
margin: const EdgeInsets.only(bottom: 12),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(15),
),
child: ListTile(
leading: const Icon(Icons.engineering, color: Colors.blue, size: 30),
title: Text(
name,
style: const TextStyle(
color: Colors.white,
fontSize: 18,
fontWeight: FontWeight.bold,
),
),
trailing: IconButton(
icon: const Icon(Icons.delete, color: Colors.red),
onPressed: () => deleteWorker(index),
),
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => CategoryWorkersPage(title: name),
),
);
},
),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFF0B0F1A),

appBar: AppBar(
  title: const Text("العمال"),
  actions: [
    IconButton(
      icon: const Icon(Icons.add),
      onPressed: () {
        showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text("إضافة قسم"),
            content: TextField(
              controller: newWorker,
              decoration: const InputDecoration(hintText: "اسم القسم"),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text("إلغاء"),
              ),
              ElevatedButton(
                onPressed: () {
                  addWorker();
                  Navigator.pop(dialogContext);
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

body: ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: workerTypes.length,
itemBuilder: (context, index) {
return workerCard(workerTypes[index], index);
},
),
);

}
}

/* ================= WORKERS ================= */
class CategoryWorkersPage extends StatefulWidget {
final String title;

const CategoryWorkersPage({super.key, required this.title});

@override
State<CategoryWorkersPage> createState() => _CategoryWorkersPageState();
}
class _CategoryWorkersPageState extends State<CategoryWorkersPage> {
final TextEditingController newWorker = TextEditingController();

List<Map<String, dynamic>> workers = [];

@override
void initState() {
super.initState();
loadWorkers();
}

Future<void> loadWorkers() async {
List data = await ApiService.getWorkers();

workers = List<Map<String, dynamic>>.from(
data.where(
(e) =>
e["source"] == "عمال" &&
e["category"] == widget.title,
),
);

setState(() {});

}

Future<void> addWorker() async {
print("Add Worker Pressed");

if (newWorker.text.trim().isEmpty) return;

print(newWorker.text);

bool success = await ApiService.addWorker({

"name": newWorker.text.trim(),
"source": "عمال",
"category": widget.title,

});

print(success);

if (success) {
loadWorkers();
}

newWorker.clear();
}

Future<void> deleteWorker(int id) async {
if (!await confirmDelete(context)) return;

bool success = await ApiService.deleteWorker(id);

if (success) {
loadWorkers();
}

}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text(widget.title),
actions: [
IconButton(
icon: const Icon(Icons.add),
onPressed: () {
showDialog(
context: context,
builder: (_) => AlertDialog(
title: const Text("إضافة عامل"),
content: TextField(
controller: newWorker,
decoration: const InputDecoration(
hintText: "اكتب اسم العامل",
),
),
actions: [
TextButton(
onPressed: () => Navigator.pop(context),
child: const Text("إلغاء"),
),
ElevatedButton(
onPressed: () async {
await addWorker();
Navigator.pop(context);
},
child: const Text("إضافة"),
),
],
),
);
},
)
],
),
body: ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: workers.length,
itemBuilder: (context, index) {
final worker = workers[index];


  return Card(
    child: ListTile(
      title: Text(worker["name"]),

      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.arrow_forward_ios),

          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              deleteWorker(int.parse(worker["id"].toString()));
            },
          ),
        ],
      ),

      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WorkPage(
              title: worker["name"],
              source: "عمال",
            ),
          ),
        );
      },
    ),
  );
},

),
);

}
}
class SuppliersHome extends StatefulWidget {

const SuppliersHome({super.key});

@override
State<SuppliersHome> createState() => _SuppliersHomeState();
}

class _SuppliersHomeState extends State<SuppliersHome> {
final TextEditingController typeController = TextEditingController();

List<String> supplierTypes = [];

@override
void initState() {
  super.initState();
  loadTypes();
}

Future<void> loadTypes() async {
  final types = await ApiService.getCategories("موردين");
  if (mounted) setState(() => supplierTypes = types);
}

Future<void> addType() async {
  final name = typeController.text.trim();
  if (name.isEmpty) return;

  typeController.clear();
  await ApiService.addCategory("موردين", name);
  await loadTypes();
}

Future<void> deleteType(String name) async {
  if (!await confirmDelete(context)) return;

  await ApiService.deleteCategory("موردين", name);
  await loadTypes();
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("الموردين"),
backgroundColor: Colors.green,
centerTitle: true,
elevation: 3,
actions: [
IconButton(
icon: const Icon(Icons.add),
onPressed: () {
showDialog(
context: context,
builder: (_) => AlertDialog(
title: const Text("إضافة نوع"),
content: TextField(
controller: typeController,
decoration: const InputDecoration(
hintText: "اكتب النوع",
),
),
actions: [
TextButton(
onPressed: () => Navigator.pop(context),
child: const Text("إلغاء"),
),
ElevatedButton(
onPressed: () {
addType();
Navigator.pop(context);
},
child: const Text("إضافة"),
),
],
),
);
},
)
],
),

     body: Container(
 color: const Color(0xFF0B0F1A),
   child: ListView.builder(
  padding: const EdgeInsets.all(16),
     itemCount: supplierTypes.length,
      itemBuilder: (context, index) {
       return Card(
       elevation: 5,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      child: ListTile(
        leading: const Icon(Icons.store, color: Colors.green),

        title: Text(
          supplierTypes[index],
          style: const TextStyle(
             color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => deleteType(supplierTypes[index]),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SupplierCategoryPage(
                title: supplierTypes[index],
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

/* ================= CATEGORY PAGE ================= */

class SupplierCategoryPage extends StatefulWidget {
final String title;

const SupplierCategoryPage({super.key, required this.title});

@override
State<SupplierCategoryPage> createState() => _SupplierCategoryPageState();
}

class _SupplierCategoryPageState extends State<SupplierCategoryPage> {
final TextEditingController supplierController = TextEditingController();

List<Map<String, dynamic>> suppliers = [];
Future<void> loadSuppliers() async {
final data = await ApiService.getSuppliers();

suppliers = List<Map<String, dynamic>>.from(
data.where(
(e) => e["category"] == widget.title,
),
);

setState(() {});
}
Future<void> addSupplier() async {
if (supplierController.text.trim().isEmpty) return;

bool success = await ApiService.addSupplier({
"name": supplierController.text.trim(),
"category": widget.title,
});

if (success) {
await loadSuppliers();
}

supplierController.clear();
}
@override
void initState() {
super.initState();
loadSuppliers();
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text(widget.title),
backgroundColor: Colors.green,
actions: [
IconButton(
icon: const Icon(Icons.add),
onPressed: () {
showDialog(
context: context,
builder: (_) => AlertDialog(
title: const Text("إضافة مورد"),
content: TextField(
controller: supplierController,
decoration: const InputDecoration(
hintText: "اسم المورد",
),
),
actions: [
TextButton(
onPressed: () => Navigator.pop(context),
child: const Text("إلغاء"),
),
ElevatedButton(
onPressed: () {
addSupplier();
Navigator.pop(context);
},
child: const Text("إضافة"),
),
],
),
);
},
)
],
),

body: Container(
color: const Color(0xFF0B0F1A),
child: ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: suppliers.length,
itemBuilder: (context, index) {
final s = suppliers[index];


    return Card(
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: const Icon(Icons.person, color: Colors.green),
        title: Text(
          s["name"],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("📅 ${s["date"]}"),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
         onPressed: () async {

if (!await confirmDelete(context)) return;

bool success = await ApiService.deleteSupplier(
int.parse(s["id"].toString()),
);

if (success) {
loadSuppliers();
}
},
),
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => WorkPage(
title: s["name"],
source: "موردين",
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
/*==============work page=======*/
class WorkPage extends StatefulWidget {
final String title;
final String source;

const WorkPage({
super.key,
required this.title,
required this.source,
});

@override
State<WorkPage> createState() => _WorkPageState();
}

class _WorkPageState extends State<WorkPage>
with SingleTickerProviderStateMixin {
final TextEditingController paymentNote = TextEditingController();

final TextEditingController searchController = TextEditingController();
String searchText = "";

late TabController tab;

final desc = TextEditingController();
final qty = TextEditingController();
final price = TextEditingController();
final note = TextEditingController();
final paid = TextEditingController();

List<Map<String, dynamic>> works = [];
List<Map<String, dynamic>> payments = [];

Future<void> loadWorks() async {
  final data = await ApiService.getWorks();

  print(data);

  works = List<Map<String, dynamic>>.from(
    data.where(
      (e) =>
          e["name"] == widget.title &&
          e["source"] == widget.source,
    ),
  );


  if (works.isNotEmpty) {
    print(works.first);
  }

  setState(() {});
}

Future<void> loadPayments() async {
final data = await ApiService.getPayments();

payments = List<Map<String, dynamic>>.from(
data.where(
(e) =>
e["name"] == widget.title &&
e["source"] == widget.source,
),
);

setState(() {});
}

Future<void> removeWork(int id) async {
  if (!await confirmDelete(context)) return;

  await ApiService.deleteWork(id);
  await loadWorks();
}

Future<void> removePayment(int id) async {
  if (!await confirmDelete(context)) return;

  await ApiService.deletePayment(id);
  await loadPayments();
}

@override
void initState() {
super.initState();

tab = TabController(length: 3, vsync: this);

loadWorks();
loadPayments();

searchController.addListener(() {
setState(() {
searchText = searchController.text;
});
});
}

double get totalWork => works.fold(
0.0,
(s, w) => s + double.parse(w["total"].toString()),
);
double get totalPaid => payments.fold(
0.0,
(s, p) => s + double.parse(p["amount"].toString()),
);
double get remaining => totalWork - totalPaid;

void addWork() async {
print("Button Pressed");

final q = parsePositiveNumber(qty.text);
final p = parsePositiveNumber(price.text);
if (q == null || p == null) {
  showInvalidNumber(context);
  return;
}

Map<String, dynamic> data = {
"date": DateTime.now().toString().split(" ")[0],
"desc": desc.text,
"qty": q,
"price": p,
"total": q * p,
"note": note.text,
"name": widget.title,
"source": widget.source,
};

print(widget.title);
print(widget.source);
print(data);

bool success = await ApiService.addWork(data);

print("Result = $success");

if (success) {
await loadWorks();

desc.clear();
qty.clear();
price.clear();
note.clear();

}
}
void addPay() async {
final p = parsePositiveNumber(paid.text);
if (p == null) {
  showInvalidNumber(context);
  return;
}

Map<String, dynamic> data = {
"date": DateTime.now().toString().split(" ")[0],
"amount": p,
"note": paymentNote.text,
"name": widget.title,
"source": widget.source,
};

bool success = await ApiService.addPayment(data);

if (success) {
await loadPayments();
}

paid.clear();
paymentNote.clear();
}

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

  // ================= WORK TAB =================
  Column(

children: [

// البحث
Padding(
padding: const EdgeInsets.all(8),
child: TextField(
controller: searchController,
decoration: const InputDecoration(
labelText: "بحث",
prefixIcon: Icon(Icons.search),
),
),
),

// الإدخال
TextField(controller: desc, decoration: const InputDecoration(labelText: "البيان")),
TextField(controller: qty, decoration: const InputDecoration(labelText: "الكمية")),
TextField(controller: price, decoration: const InputDecoration(labelText: "السعر")),
TextField(controller: note, decoration: const InputDecoration(labelText: "ملاحظات")),

ElevatedButton(
onPressed: addWork,
child: const Text("إضافة"),
),

// الجدول
Expanded(
child: SingleChildScrollView(
scrollDirection: Axis.horizontal,
child: SingleChildScrollView(
child: DataTable(
columnSpacing: 20,
headingRowColor: MaterialStateProperty.all(
const Color(0xFF1F2937),
),
columns: const [
DataColumn(label: Text("التاريخ")),
DataColumn(label: Text("البيان")),
DataColumn(label: Text("الكمية")),
DataColumn(label: Text("السعر")),
DataColumn(label: Text("الإجمالي")),
DataColumn(label: Text("الملاحظات")),
DataColumn(label: Text("التحكم")),
],
rows: works
.where((w) =>
    (w["description"] ?? "").toString().toLowerCase().contains(searchText.toLowerCase()) ||
    (w["note"] ?? "").toString().toLowerCase().contains(searchText.toLowerCase())
)
.map((w) {
return DataRow(
cells: [
DataCell(Text(w["date"].toString())),
DataCell(Text((w["description"] ?? "").toString())),
DataCell(Text(w["qty"].toString())),
DataCell(Text(w["price"].toString())),

      DataCell(
        Text(
          w["total"].toString(),
          style: const TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      DataCell(Text(w["note"] ?? "")),

      DataCell(
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                removeWork(w["id"] as int);
              },
            ),
          ],
        ),
      ),
    ],
  );
}).toList(),

),
),

),
),
],
),

  // ================= PAYMENTS =================
  Column(
    children: [
      TextField(
        controller: paid,
        decoration:
            const InputDecoration(labelText: "مدفوع"),
      ),
      TextField(
        controller: paymentNote,
        decoration:
            const InputDecoration(labelText: "ملاحظات"),
      ),
      ElevatedButton(
        onPressed: addPay,
        child: const Text("تسجيل"),
      ),

      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            border: TableBorder.all(),
            columnWidths: const {
              0: FixedColumnWidth(150),
              1: FixedColumnWidth(150),
              2: FixedColumnWidth(250),
              3: FixedColumnWidth(80),
            },
            children: [
              const TableRow(
                decoration: BoxDecoration(color: Colors.grey),
                children: [
                 Padding(


padding: EdgeInsets.all(8),
child: Text(
"📅 التاريخ",
style: TextStyle(
color: Colors.black,
fontWeight: FontWeight.bold,
),
),
),

Padding(
padding: EdgeInsets.all(8),
child: Text(
"💰 المبلغ",
style: TextStyle(
color: Colors.black,
fontWeight: FontWeight.bold,
),
),
),

Padding(
padding: EdgeInsets.all(8),
child: Text(
"📝 الملاحظات",
style: TextStyle(
color: Colors.black,
fontWeight: FontWeight.bold,
),
),
),
Padding(
padding: EdgeInsets.all(8),
child: Text("حذف", style: TextStyle(color: Colors.black)),
),
],
),

              ...payments.map(
                (p) => TableRow(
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
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(p["note"].toString()),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => removePayment(p["id"] as int),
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


// ================= SUMMARY =================
SingleChildScrollView(
child: Column(
children: [
const SizedBox(height: 10),

    Card(
      child: ListTile(
        title: const Text("إجمالي الشغل"),
        trailing: Text("$totalWork"),
      ),
    ),
    Card(
      child: ListTile(
        title: const Text("المدفوع"),
        trailing: Text("$totalPaid"),
      ),
    ),
    Card(
      color: Colors.red,
      child: ListTile(
        title: const Text("المتبقي"),
        trailing: Text("$remaining"),
      ),
    ),
  ],
),

),
],

),
);

}}
/* ================= COMPANIES ================= */
class CompaniesHome extends StatefulWidget {
const CompaniesHome({super.key});

@override
State<CompaniesHome> createState() => _CompaniesHomeState();
}
class _CompaniesHomeState extends State<CompaniesHome> {
final TextEditingController newCompany = TextEditingController();

List<Map<String, dynamic>> companies = [];

@override
void initState() {
super.initState();
loadCompanies();
}

Future<void> loadCompanies() async {
companies = List<Map<String, dynamic>>.from(
await ApiService.getCompanies(),
);

setState(() {});

}

Future<void> addCompany() async {
if (newCompany.text.trim().isEmpty) return;

bool success = await ApiService.addCompany({
"name": newCompany.text.trim(),
});

if (success) {
await loadCompanies();
}

newCompany.clear();

}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("الشركات"),
backgroundColor: Colors.orange,
actions: [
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
onPressed: () => Navigator.pop(context),
child: const Text("إلغاء"),
),
ElevatedButton(
onPressed: () async {
await addCompany();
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
companies[index]["name"],
style: const TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
),
),
trailing: Row(
mainAxisSize: MainAxisSize.min,
children: [
const Icon(
Icons.arrow_forward_ios,
color: Colors.white,
size: 18,
),
IconButton(
icon: const Icon(
Icons.delete,
color: Colors.red,
),
onPressed: () async {
if (!await confirmDelete(context)) return;

bool success =
await ApiService.deleteCompany(
int.parse(
companies[index]["id"].toString(),
),
);


                if (success) {
                  loadCompanies();
                }
              },
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CompanyDetailsPage(
                title: companies[index]["name"],
                source: "شركات",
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
final String source;

const CompanyDetailsPage({
super.key,
required this.title,
required this.source,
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

Future<void> loadWorks() async {
works = List<Map<String, dynamic>>.from(
(await ApiService.getWorks()).where(
(e) =>
e["name"] == widget.title &&
e["source"] == widget.source,
),
);

setState(() {});
}
Future<void> generatePdf() async {
print("PDF Clicked");
final font = pw.Font.ttf(
await rootBundle.load("assets/fonts/Cairo-Regular.ttf"),
);

final pdf = pw.Document(
theme: pw.ThemeData.withFont(
base: font,
bold: font,
),
);

final logo = pw.MemoryImage(
(await rootBundle.load("assets/logo.png"))
.buffer
.asUint8List(),
);

pdf.addPage(
pw.MultiPage(
build: (context) => [
pw.Directionality(
textDirection: pw.TextDirection.rtl,
child: pw.Column(
crossAxisAlignment: pw.CrossAxisAlignment.start,
children: [

pw.Container(
width: double.infinity,
padding: const pw.EdgeInsets.all(15),
decoration: pw.BoxDecoration(
color: PdfColors.blueGrey800,
borderRadius: pw.BorderRadius.circular(8),
),

child: pw.Row(
mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
crossAxisAlignment: pw.CrossAxisAlignment.center,
children: [

pw.Image(
logo,
width: 80,
height: 80,
),

pw.Column(
children: [
pw.Text(
"كشف حساب",
style: pw.TextStyle(
font: font,
fontSize: 28,
fontWeight: pw.FontWeight.bold,
color: PdfColors.white,
),
),
pw.SizedBox(height: 6),
pw.Text(
"شركة إياد إنجنير للمقاولات والتوريدات",
style: pw.TextStyle(
font: font,
fontSize: 14,
color: PdfColors.white,
),
),
],
),

pw.SizedBox(width: 80),
],

),
),

pw.Divider(
thickness: 2,
color: PdfColors.amber700,
),

pw.SizedBox(height: 20),

pw.Container(
padding: const pw.EdgeInsets.all(12),
decoration: pw.BoxDecoration(
border: pw.Border.all(),
borderRadius: pw.BorderRadius.circular(8),
),
child: pw.Column(
crossAxisAlignment: pw.CrossAxisAlignment.start,
children: [
pw.Text("الاسم : ${widget.title}", style: pw.TextStyle(font: font)),
pw.SizedBox(height: 5),
pw.Text("النوع : ${widget.source}", style: pw.TextStyle(font: font)),
pw.SizedBox(height: 5),
pw.Text(
"تاريخ الطباعة : ${DateTime.now().toString().split(" ")[0]}",
style: pw.TextStyle(font: font),
),
],
),
),

pw.SizedBox(height: 20),

pw.TableHelper.fromTextArray(
border: pw.TableBorder.all(
color: PdfColors.grey700,
),

headerDecoration: const pw.BoxDecoration(
color: PdfColors.blueGrey100,
),

headerStyle: pw.TextStyle(
font: font,
fontWeight: pw.FontWeight.bold,
fontSize: 12,
),

cellStyle: pw.TextStyle(
font: font,
fontSize: 11,
),

cellAlignment: pw.Alignment.center,

headers: const [
"م",
"التاريخ",
"البيان",
"الكمية",
"السعر",
"الإجمالي",
],

data: List.generate(works.length, (i) {
final e = works[i];

return [
(i + 1).toString(),
e["date"],
e["description"],
e["qty"].toString(),
e["price"].toString(),
e["total"].toString(),
];
}),

),
pw.SizedBox(height: 20),

pw.Text(
"سجل المدفوعات",
style: pw.TextStyle(
font: font,
fontSize: 18,
fontWeight: pw.FontWeight.bold,
),
),

pw.SizedBox(height: 10),

pw.TableHelper.fromTextArray(
border: pw.TableBorder.all(
color: PdfColors.grey700,
),

headerDecoration: const pw.BoxDecoration(
color: PdfColors.green100,
),

headerStyle: pw.TextStyle(
font: font,
fontWeight: pw.FontWeight.bold,
),

cellStyle: pw.TextStyle(
font: font,
),

cellAlignment: pw.Alignment.center,

headers: const [
"م",
"التاريخ",
"الدفعة",
"الملاحظات",
],

data: List.generate(payments.length, (i) {
final e = payments[i];

return [
(i + 1).toString(),
e["date"],
e["amount"].toString(),
e["note"] ?? "",
];
}),
),


    pw.SizedBox(height: 20),


pw.Container(
padding: const pw.EdgeInsets.all(12),
decoration: pw.BoxDecoration(
border: pw.Border.all(color: PdfColors.grey),
borderRadius: pw.BorderRadius.circular(8),
),

child: pw.Column(
children: [
pw.Row(
mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
children: [
pw.Text(
"عدد الأعمال : ${works.length}",
style: pw.TextStyle(font: font),
),
pw.Text(
"عدد الدفعات : ${payments.length}",
style: pw.TextStyle(font: font),
),
],
),

pw.SizedBox(height: 15),

pw.Row(
mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
children: [
pw.Text("إجمالي الأعمال", style: pw.TextStyle(font: font)),
pw.Text(totalWork.toStringAsFixed(2),
style: pw.TextStyle(font: font)),
],
),

pw.Divider(),

pw.Row(
mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
children: [
pw.Text("إجمالي المدفوع", style: pw.TextStyle(font: font)),
pw.Text(totalPaid.toStringAsFixed(2),
style: pw.TextStyle(font: font)),
],
),

pw.Divider(),

pw.Row(
mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
children: [
pw.Text("المتبقي", style: pw.TextStyle(font: font)),
pw.Text(
remaining.toStringAsFixed(2),
style: pw.TextStyle(
font: font,
fontWeight: pw.FontWeight.bold,
color: remaining > 0
? PdfColors.red
: PdfColors.green,
),
),
],
),
],

),
),
pw.SizedBox(height: 50),

pw.Row(
mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
children: [

pw.Column(
children: [
pw.Text("المحاسب الأول", style: pw.TextStyle(font: font)),
pw.SizedBox(height: 35),
pw.Text("................", style: pw.TextStyle(font: font)),
],
),

pw.Column(
children: [
pw.Text("المحاسب الثاني", style: pw.TextStyle(font: font)),
pw.SizedBox(height: 35),
pw.Text("................", style: pw.TextStyle(font: font)),
],
),

pw.Column(
children: [
pw.Text("المدير", style: pw.TextStyle(font: font)),
pw.SizedBox(height: 35),
pw.Text("................", style: pw.TextStyle(font: font)),
],
),

],
),
],
),
),
],
),
);

await Printing.layoutPdf(
onLayout: (format) async => pdf.save(),
);
}
Future<void> loadPayments() async {
payments = List<Map<String, dynamic>>.from(
(await ApiService.getPayments()).where(
(e) =>
e["name"] == widget.title &&
e["source"] == widget.source,
),
);

setState(() {});
}
Future<void> removeWork(int id) async {
  if (!await confirmDelete(context)) return;

  await ApiService.deleteWork(id);
  await loadWorks();
}

Future<void> removePayment(int id) async {
  if (!await confirmDelete(context)) return;

  await ApiService.deletePayment(id);
  await loadPayments();
}

@override
void initState() {
super.initState();

tab = TabController(length: 3, vsync: this);

loadWorks();
loadPayments();
}

double get totalQty => works.fold(
0.0,
(s, w) => s + double.parse(w["qty"].toString()),
);

double get totalWork => works.fold(
0.0,
(s, w) => s + double.parse(w["total"].toString()),
);

double get totalPaid => payments.fold(
0.0,
(s, p) => s + double.parse(p["amount"].toString()),
);

double get remaining => totalWork - totalPaid;

// إضافة شغل
void addWork() async {
    print("Button Pressed");
final q = parsePositiveNumber(qty.text);
final p = parsePositiveNumber(price.text);
if (q == null || p == null) {
  showInvalidNumber(context);
  return;
}

Map<String, dynamic> data = {
"date": DateTime.now().toString().split(" ")[0],
"desc": desc.text,
"qty": q,
"price": p,
"total": q * p,
"note": note.text,
"name": widget.title,
"source": widget.source,
};

bool success = await ApiService.addWork(data);

if (success) {
  await loadWorks();

  desc.clear();
  qty.clear();
  price.clear();
  note.clear();

}
}
// إضافة دفعة
void addPayment() async {
final p = parsePositiveNumber(paid.text);
if (p == null) {
  showInvalidNumber(context);
  return;
}

Map<String, dynamic> data = {
"date": DateTime.now().toString().split(" ")[0],
"amount": p,
"note": paymentNote.text,
"name": widget.title,
"source": widget.source,
};

bool success = await ApiService.addPayment(data);

if (success) {
await loadPayments();
}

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
actions: [


IconButton(
icon: const Icon(Icons.print),
  tooltip: "طباعة",
      onPressed: () async {
        await generatePdf();
      },
),
],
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
  onPressed: () {
    addWork();
  },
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
      6: FixedColumnWidth(150),
      
    },

    children: [

      // HEADER
      const TableRow(
        decoration: BoxDecoration( color: Color(0xFF1E3A5F)),
        children: [
          Padding(padding: EdgeInsets.all(8), child: Text("التاريخ")),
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
        child: Text(w["date"] ?? ""), // التاريخ
      ),

          Padding(
            padding: const EdgeInsets.all(8),
           child: Text((w["description"] ?? "").toString()),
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
              removeWork(w["id"] as int);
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
border: TableBorder.all(color: Color(0xFFE8F5E9)),


columnWidths: const {
  0: FixedColumnWidth(120),
  1: FixedColumnWidth(120),
  2: FixedColumnWidth(200),
  3: FixedColumnWidth(80),
},

children: [

  const TableRow(
    decoration: BoxDecoration( color: Color(0xFF1E3A5F),),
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
          removePayment(p["id"] as int);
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
