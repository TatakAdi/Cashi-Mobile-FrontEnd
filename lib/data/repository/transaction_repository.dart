import 'package:cashi_finance_app/core/services/network_client.dart';
import 'package:cashi_finance_app/core/services/storage.service.dart';
import 'package:cashi_finance_app/data/api/transaction.dart';
import 'package:cashi_finance_app/data/models/transaction_model.dart';

class TransactionRepository {
  final TransactionApi api;
  final StorageService storage;

  TransactionRepository({required this.api, required this.storage});

  Future<List<TransactionModel>> getAllTransactions() async {
    try {
      final result = await api.getAllTransactions();
      // final transactionsJson = result['data'] as List<dynamic>;

      final transactions = result
          .map((json) => TransactionModel.fromJson(json))
          .toList();

      return transactions;
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal ambil data transaksi: $e");
    }
  }

  Future<TransactionModel> getOneTransaction(int id) async {
    try {
      final result = await api.getOneTransaction(id);
      return TransactionModel.fromJson(result);
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal ambil detail transaksi: $e");
    }
  }

  Future<String> createTrasaction(
    String transactionName,
    DateTime transactionDate,
    int amount,
    String category,
    String type,
    String? budget,
    String? note,
  ) async {
    final result = await api.createTransaction(
      transactionName,
      transactionDate,
      amount,
      category,
      type,
      budget,
      note,
    );

    return result['message'] ?? "Transaksi berhasil dibuat";
  }

  Future<String> editTransaction(
    int id,
    String transactionName,
    DateTime transactionDate,
    int amount,
    String category,
    String type,
    String? budget,
    String? note,
  ) async {
    try {
      final result = await api.editTransaction(
        id,
        transactionName,
        transactionDate,
        amount,
        category,
        type,
        budget,
        note,
      );
      return result['message'] ?? "Transaksi berhasil diupdate";
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal mengupdate transaksi: $e");
    }
  }

  Future<String> deleteTransaction(int id) async {
    try {
      final result = await api.deleteTransaction(id);
      return result['message'] ?? "Transaksi berhasil dihapus";
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal menghapus transaksi: $e");
    }
  }
}
