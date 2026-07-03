import 'package:flutter/material.dart';
import 'package:eyad_engineer/widgets/app_card.dart';
import 'package:eyad_engineer/pages/workers/workers_home.dart';
import 'package:eyad_engineer/pages/suppliers/suppliers_home.dart';
import 'package:eyad_engineer/pages/companies/companies_home.dart';
import 'package:eyad_engineer/cash_box_page.dart';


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
              ],
            ),
          ),
        ],
      ),
    );
  }
}