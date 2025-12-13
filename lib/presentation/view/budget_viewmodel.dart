import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../core/services/network_client.dart';
import '../../data/repository/auth_repository.dart';
import "../../data/models/budget_model.dart";
import "../../data/repository/budget_repository.dart";

class BudgetViewmodel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final BudgetRepository _budgetRepository;

  BudgetViewmodel(this._authRepository, this._budgetRepository);

  UserModel? _user;
  UserModel? get user => _user;

  List<BudgetModel> _budget = [];
  List<BudgetModel> get budget => _budget;

  bool _loading = true;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  Future<void> loadUser({UserModel? args}) async {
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

      _budget = await _budgetRepository.getAllBudget();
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

  Future<void> refresh() async {
    _loading = true;
    notifyListeners();

    try {
      _budget = await _budgetRepository.getAllBudget();
      _errorMessage = null;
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
}
