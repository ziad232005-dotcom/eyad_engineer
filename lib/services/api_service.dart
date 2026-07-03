import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const baseUrl = "http://localhost/eyad_api/";

static Future<bool> addWork(Map data) async {
  final res = await http.post(
    Uri.parse("${baseUrl}add_work.php"),
    headers: {
      "Content-Type": "application/json",
    },
    body: jsonEncode(data),
  );

  print(res.body);

  final result = jsonDecode(res.body);

  return result["status"] == "success";
}


  static Future<bool> addPayment(Map data) async {
    final res = await http.post(
      Uri.parse("${baseUrl}add_payment.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    return res.statusCode == 200;
  }
static Future<bool> deleteWork(int id) async {
  final response = await http.post(
    Uri.parse("$baseUrl/delete_work.php"),
    headers: {
      "Content-Type": "application/json",
    },
    body: jsonEncode({
      "id": id,
    }),
  );

  final data = jsonDecode(response.body);

  return data["status"] == "success";
}
  static Future<List> getWorks() async {
  final response = await http.get(
    Uri.parse("${baseUrl}get_works.php"),
  );

  print(response.body);

  return jsonDecode(response.body);
}

static Future<List> getPayments() async {
  final response = await http.get(
    Uri.parse("${baseUrl}get_payments.php"),
  );

  print(response.body);

  return jsonDecode(response.body);

}
static Future<bool> addWorker(Map data) async {
  final res = await http.post(
    Uri.parse("${baseUrl}add_worker.php"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode(data),
  );

  return res.statusCode == 200;
}

static Future<List> getWorkers() async {
  final res = await http.get(
    Uri.parse("${baseUrl}get_workers.php"),
  );

  return jsonDecode(res.body);
}

static Future<bool> deleteWorker(int id) async {
  final res = await http.post(
    Uri.parse("${baseUrl}delete_worker.php"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"id": id}),
  );

  return res.statusCode == 200;
}
static Future<bool> addSupplier(Map data) async {
  final res = await http.post(
    Uri.parse("${baseUrl}add_supplier.php"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode(data),
  );

  return res.statusCode == 200;
}

static Future<List> getSuppliers() async {
  final res = await http.get(
    Uri.parse("${baseUrl}get_suppliers.php"),
  );

  return jsonDecode(res.body);
}

static Future<bool> deleteSupplier(int id) async {
  final res = await http.post(
    Uri.parse("${baseUrl}delete_supplier.php"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"id": id}),
  );

  return res.statusCode == 200;
}
static Future<bool> addCompany(Map data) async {
  final res = await http.post(
    Uri.parse("${baseUrl}add_company.php"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode(data),
  );

  return res.statusCode == 200;
}

static Future<List> getCompanies() async {
  final res = await http.get(
    Uri.parse("${baseUrl}get_companies.php"),
  );

  return jsonDecode(res.body);
}

static Future<bool> deleteCompany(int id) async {
  final res = await http.post(
    Uri.parse("${baseUrl}delete_company.php"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"id": id}),
  );

  return res.statusCode == 200;

}
static Future<List<Map<String, dynamic>>> getCash() async {
  final res = await http.get(
    Uri.parse("${baseUrl}get_payments.php"),
  );

  return List<Map<String, dynamic>>.from(
    jsonDecode(res.body),
  );
}
}
