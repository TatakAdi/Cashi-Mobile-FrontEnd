import 'package:flutter/material.dart';
import '../../data/repository/budget_repository.dart';
import '../../data/models/budget_model.dart';
import '../../core/services/network_client.dart';

class EditBudgetViewModel extends ChangeNotifier {
  final BudgetRepository _budgetRepository;

  EditBudgetViewModel(this._budgetRepository);

  bool _loading = false;
  bool get loading => _loading;

  bool _loadingBudget = false;
  bool get loadingBudget => _loadingBudget;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  bool _success = false;
  bool get success => _success;

  String? _successMessage;
  String? get successMessage => _successMessage;

  BudgetModel? _budget;
  BudgetModel? get budget => _budget;

  // Fetch budget detail untuk pre-fill form
  Future<void> fetchBudgetDetail(int id) async {
    _loadingBudget = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _budget = await _budgetRepository.getOneBudget(id);
      _loadingBudget = false;
      notifyListeners();
    } on UnauthorizedException {
      _sessionExpired = true;
      _loadingBudget = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _loadingBudget = false;
      notifyListeners();
    }
  }

  // Update budget
  Future<bool> updateBudget({
    required int id,
    required String budgetName,
    required int amount,
    required String category,
    required String month,
    required int year,
  }) async {
    _loading = true;
    _errorMessage = null;
    _success = false;
    notifyListeners();

    try {
      final message = await _budgetRepository.editBudget(
        id,
        budgetName,
        amount,
        category,
        month,
        year,
      );

      _successMessage = message;
      _success = true;
      _loading = false;
      notifyListeners();
      return true;
    } on UnauthorizedException {
      _sessionExpired = true;
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  void resetState() {
    _loading = false;
    _errorMessage = null;
    _success = false;
    _successMessage = null;
    _sessionExpired = false;
    notifyListeners();
  }
}
