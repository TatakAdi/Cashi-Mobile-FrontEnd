import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/repository/auth_repository.dart';

class HomeViewmodel extends ChangeNotifier {
  final AuthRepository _authRepository;

  UserModel? _user;
  UserModel? get user => _user;

  bool _loading = true;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  HomeViewmodel(this._authRepository);

  Future<void> loadUser({UserModel? args}) async {
    _loading = true;
    notifyListeners();

    if (args != null) {
      _user = args;
      _loading = false;
      notifyListeners();
      return;
    }

    try {
      final localUser = await _authRepository.storage.getUser();
      if (localUser != null) {
        _user = localUser;
      } else {
        _user = await _authRepository.getUser();
      }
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
