import 'package:flutter/material.dart';
import '../../data/repository/budget_repository.dart';
import '../../core/services/network_client.dart';

class AddBudgetViewmodel extends ChangeNotifier {
  final BudgetRepository _budgetRepository;

  AddBudgetViewmodel(this._budgetRepository);

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  bool _success = false;
  bool get success => _success;

  String? _successMessage;
  String? get successMessage => _successMessage;

  Future<bool> createBudget({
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
      final message = await _budgetRepository.createBudget(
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
