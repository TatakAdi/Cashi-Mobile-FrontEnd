import '../../data/repository/transaction_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/models/transaction_model.dart';
import '../../core/services/network_client.dart';
import 'package:cashi_finance_app/data/repository/auth_repository.dart';
import 'package:flutter/material.dart';

class TransactionViewmodel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final TransactionRepository _transactionRepository;

  TransactionViewmodel(this._authRepository, this._transactionRepository);

  UserModel? _user;
  UserModel? get user => _user;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  bool _loading = true;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  Future<void> loadUserAndTransactions({UserModel? args}) async {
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
