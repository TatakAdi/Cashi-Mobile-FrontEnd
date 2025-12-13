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

  Future<BudgetModel> getOneBudget(int id) async {
    try {
      final result = await api.getOneBudget(id);
      return BudgetModel.fromJson(result);
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal ambil detail budget: $e");
    }
  }

  Future<String> createBudget(
    String budgetName,
    int amount,
    String category,
    String month,
    int year,
  ) async {
    final result = await api.createBudget(
      budgetName,
      amount,
      category,
      month,
      year,
    );

    return result['message'] ?? "Budget berhasil dibuat";
  }

  Future<String> editBudget(
    int id,
    String budgetName,
    int amount,
    String category,
    String month,
    int year,
  ) async {
    try {
      final result = await api.editBudget(
        id,
        budgetName,
        amount,
        category,
        month,
        year,
      );
      return result['message'] ?? "Budget berhasil diupdate";
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal update budget: $e");
    }
  }

  Future<String> deleteBudget(int id) async {
    try {
      final result = await api.deleteBudget(id);
      return result['message'] ?? "Budget berhasil dihapus";
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal menghapus budget: $e");
    }
  }
}
