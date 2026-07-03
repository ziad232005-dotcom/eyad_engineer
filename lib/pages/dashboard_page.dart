import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  final double totalWork;
  final double totalPaid;
  final double remaining;
  final List<Map<String, dynamic>> payments;
  final TextEditingController paid;
  final TextEditingController paymentNote;
  final VoidCallback onAdd;

  const DashboardPage({
    super.key,
    required this.totalWork,
    required this.totalPaid,
    required this.remaining,
    required this.payments,
    required this.paid,
    required this.paymentNote,
    required this.onAdd,
  });

 @override
Widget build(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
  children: [
    /// ====== الملخص ======
    Row(
      children: [
        Expanded(
          child: Card(
            color: const Color(0xFF111827),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Text(
                    "إجمالي الشغل",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$totalWork",
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Expanded(
          child: Card(
            color: const Color(0xFF111827),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Text(
                    "المدفوع",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$totalPaid",
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Expanded(
          child: Card(
            color: const Color(0xFF111827),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Text(
                    "المتبقي",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$remaining",
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),

    const SizedBox(height: 15),

    /// ====== الفورم ======
    Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          TextField(
            controller: paid,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
            decoration: const InputDecoration(
              labelText: "المبلغ المدفوع",
              labelStyle: TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: paymentNote,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
            decoration: const InputDecoration(
              labelText: "ملاحظات",
              labelStyle: TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onAdd,
              child: const Text(
                "تسجيل",
                style: TextStyle(fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    ),

    const SizedBox(height: 15),

    /// ====== الجدول ======
    Expanded(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          border: TableBorder.all(color: Colors.white24),
          columnWidths: const {
            0: FixedColumnWidth(180),
            1: FixedColumnWidth(150),
            2: FixedColumnWidth(250),
          },
          children: [
            const TableRow(
              decoration: BoxDecoration(
                color: Color(0xFF1F2937),
              ),
              children: [
                Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    "📅 التاريخ",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    "💰 المبلغ",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(10),
                  child: Text(
                    "📝 الملاحظات",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            ...payments.map(
              (p) => TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      p["date"].toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      p["amount"].toString(),
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      p["note"].toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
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
  );
}
}