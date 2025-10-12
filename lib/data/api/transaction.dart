import 'dart:convert';
import 'package:cashi_finance_app/core/services/network_client.dart';

class TransactionApi {
  final NetworkClient client;
  TransactionApi(this.client);

  Future<List<dynamic>> getAllTransactions() async {
    final response = await client.get("/transactions/transaction");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] as List<dynamic>;
    } else {
      throw Exception("Gagal ambil data transaksi: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getOneTransaction(int id) async {
    final response = await client.get("/transactions/transaction/$id");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] as Map<String, dynamic>;
    } else {
      throw Exception("Gagal ambil detail transaksi: ${response.body}");
    }
  }
}
