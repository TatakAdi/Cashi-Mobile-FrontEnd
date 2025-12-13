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

  Future<Map<String, dynamic>> createTransaction(
    String transactionName,
    DateTime transactionDate,
    int amount,
    String category,
    String type,
    String? budget,
    String? note,
  ) async {
    final response = await client.post(
      "/transactions/transaction",
      body: {
        "transactionName": transactionName,
        "transactionDate": transactionDate.toIso8601String(),
        "amount": amount,
        "type": type,
        "category": category,
        "budget": budget,
        "note": note,
      },
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Pembuatan transaksi gagal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> editTransaction(
    int id,
    String transactionName,
    DateTime transactionDate,
    int amount,
    String category,
    String type,
    String? budget,
    String? note,
  ) async {
    final response = await client.put(
      "/transactions/transaction/$id",
      body: {
        "transactionName": transactionName,
        "transactionDate": transactionDate.toIso8601String(),
        "amount": amount,
        "type": type,
        "category": category,
        "budget": budget,
        "note": note,
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Edit Transaksi gagal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> deleteTransaction(int id) async {
    final response = await client.delete("/transactions/transaction/$id");
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Penghapusan transaksi gagal: ${response.body}");
    }
  }
}
