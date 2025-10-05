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
}
