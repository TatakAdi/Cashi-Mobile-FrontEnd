import '../../core/services/network_client.dart';
import 'dart:convert';

class BudgetApi {
  final NetworkClient client;
  BudgetApi(this.client);

  Future<List<dynamic>> getAllBudget() async {
    final response = await client.get("/budgets/budget");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] as List<dynamic>;
    } else {
      throw Exception("Gagal ambil data budget: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getOneBudget(int id) async {
    final response = await client.get("/budgets/budget/$id");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] as Map<String, dynamic>;
    } else {
      throw Exception("Gagal ambil detail budget: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> createBudget(
    String budgetName,
    int amount,
    String category,
    String month,
    int year,
  ) async {
    final response = await client.post(
      "/budgets/budget",
      body: {
        "budgetName": budgetName,
        "amount": amount,
        "category": category,
        "Month": month,
        "Year": year,
      },
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Pembuatan budget gagal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> editBudget(
    int id,
    String budgetName,
    int amount,
    String category,
    String month,
    int year,
  ) async {
    final response = await client.put(
      "/budgets/budget/$id",
      body: {
        "budgetName": budgetName,
        "amount": amount,
        "category": category,
        "Month": month,
        "Year": year,
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Edit budget gagal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> deleteBudget(int id) async {
    final response = await client.delete("/budgets/budget/$id");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Penghapusan budget gagal: ${response.body}");
    }
  }
}
