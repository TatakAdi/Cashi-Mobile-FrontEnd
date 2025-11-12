import 'package:cashi_finance_app/core/services/network_client.dart';
import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/budget_model.dart';
import '../../data/repository/auth_repository.dart';
import '../../data/repository/transaction_repository.dart';
import '../../data/repository/budget_repository.dart';

class HomeViewmodel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final TransactionRepository _transactionRepository;
  final BudgetRepository _budgetRepository;

  HomeViewmodel(
    this._authRepository,
    this._transactionRepository,
    this._budgetRepository,
  );

  UserModel? _user;
  UserModel? get user => _user;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  List<BudgetModel> _budgets = [];
  List<BudgetModel> get budgets => _budgets;

  bool _loading = true;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  Future<void> loadBudgetAndTransactions({UserModel? args}) async {
    _loading = true;
    notifyListeners();

    try {
      if (args != null) {
        _user = args;
      } else {
        final localUser = await _authRepository.storage.getUser();
        if (localUser != null) {
          _user = localUser;
        } else {
          _user = await _authRepository.getUser();
        }
      }

      _transactions = await _transactionRepository.getAllTransactions();
      _budgets = await _budgetRepository.getAllBudget();
    } on UnauthorizedException {
      _sessionExpired = true;
      await _authRepository.logout();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
  }
}
