import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../core/services/network_client.dart';
import '../../data/repository/auth_repository.dart';

class BudgetViewmodel extends ChangeNotifier {
  final AuthRepository _authRepository;

  BudgetViewmodel(this._authRepository);

  UserModel? _user;
  UserModel? get user => _user;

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
