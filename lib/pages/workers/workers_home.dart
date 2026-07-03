import 'package:flutter/material.dart';
import 'package:eyad_engineer/pages/workers/work_page.dart';
import 'package:eyad_engineer/pages/workers/crew_work_page.dart';
class WorkersHome extends StatefulWidget {
  const WorkersHome({super.key});

  @override
  State<WorkersHome> createState() => _WorkersHomeState();
}

class _WorkersHomeState extends State<WorkersHome> {
  final TextEditingController newWorker = TextEditingController();

  List<String> workerTypes = [
    "البنّاء",
    "اللودر",
    "العربيات",
    "المياه",
    "الجاز",
    "الطقم",
  ];

  void addWorker() {
    if (newWorker.text.isEmpty) return;

    setState(() {
      workerTypes.add(newWorker.text);
    });

    newWorker.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(
  title: const Text("العمال"),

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
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("إلغاء"),
              ),

              ElevatedButton(
                onPressed: () {
                  addWorker();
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: workerTypes
              .map(
                (name) => workerCard(
                  context,
                  name,
                  Icons.engineering,
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget workerCard(BuildContext context, String name, IconData icon) {
    return Card(
      color: const Color(0xFF111827),
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue, size: 30),
        title: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios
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
}
class CategoryWorkersPage extends StatefulWidget {
  final String title;

  const CategoryWorkersPage({super.key, required this.title});

  @override
  State<CategoryWorkersPage> createState() => _CategoryWorkersPageState();
}
class _CategoryWorkersPageState extends State<CategoryWorkersPage> {

  final TextEditingController newWorker = TextEditingController();

  List<String> workers = [];

  void addWorker() {
    if (newWorker.text.isEmpty) return;

    setState(() {
      workers.add(newWorker.text);
    });

    newWorker.clear();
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
                      onPressed: () {
                        addWorker();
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

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: workers
            .map(
              (w) => Card(
                child: ListTile(
                  title: Text(w),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                       builder: (_) => widget.title == "الطقم"
                       ? CrewWorkPage(title: w)
                        : WorkPage(title: w),
                      ),
                    );
                  },
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
