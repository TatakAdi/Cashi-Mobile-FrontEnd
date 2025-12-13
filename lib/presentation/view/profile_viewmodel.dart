import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repository/auth_repository.dart';
import '../../data/repository/category_repository.dart';
import '../../data/repository/transaction_repository.dart';
import '../../core/services/network_client.dart';

class ProfileViewmodel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final CategoryRepository _categoryRepository;
  final TransactionRepository _transactionRepository;

  ProfileViewmodel(
    this._authRepository,
    this._categoryRepository,
    this._transactionRepository,
  );

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserModel? _user;
  UserModel? get user => _user;

  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  // Filter categories by type
  List<CategoryModel> get incomeCategories =>
      _categories.where((cat) => cat.type.toLowerCase() == 'income').toList();

  List<CategoryModel> get expenseCategories =>
      _categories.where((cat) => cat.type.toLowerCase() == 'expenses').toList();

  // Filter transactions by type
  List<TransactionModel> get incomeTransactions =>
      _transactions.where((txn) => txn.type.toLowerCase() == 'income').toList();

  List<TransactionModel> get expenseTransactions => _transactions
      .where((txn) => txn.type.toLowerCase() == 'expenses')
      .toList();

  // Session expired flag
  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  Future<void> loadUserProfile() async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Load user data
      _user = await _authRepository.getUser();

      // Load categories
      _categories = await _categoryRepository.getAllCategory();

      // Load transactions
      _transactions = await _transactionRepository.getAllTransactions();

      _loading = false;
      notifyListeners();
    } on UnauthorizedException {
      _sessionExpired = true;
      _loading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    await loadUserProfile();
  }
}
