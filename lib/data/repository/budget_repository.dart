import 'dart:convert';

import '../../core/services/network_client.dart';
import '../../core/services/storage.service.dart';
import '../../data/api/budget.dart';
import '../../data/models/budget_model.dart';

class BudgetRepository {
  final BudgetApi api;
  final StorageService storage;

  BudgetRepository({required this.api, required this.storage});

  Future<List<BudgetModel>> getAllBudget() async {
    try {
      final result = await api.getAllBudget();

      final budget = result.map((json) => BudgetModel.fromJson(json)).toList();

      return budget;
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal ambil data budget: $e");
    }
  }
}
