import 'package:flutter/material.dart';
import '../../data/models/category_model.dart';
import '../../data/repository/category_repository.dart';
import '../../core/services/network_client.dart';

class CategoryListViewmodel extends ChangeNotifier {
  final CategoryRepository _categoryRepository;

  CategoryListViewmodel(this._categoryRepository);

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  // Filter categories by type
  List<CategoryModel> get incomeCategories =>
      _categories.where((cat) => cat.type.toLowerCase() == 'income').toList();

  List<CategoryModel> get expenseCategories =>
      _categories.where((cat) => cat.type.toLowerCase() == 'expenses').toList();

  // Session expired flag
  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  Future<void> loadCategories() async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await _categoryRepository.getAllCategory();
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

  Future<void> refreshCategories() async {
    await loadCategories();
  }

  Future<bool> deleteCategory(int categoryId) async {
    try {
      await _categoryRepository.deleteCategory(categoryId);

      // Remove from local list
      _categories.removeWhere((cat) => cat.id == categoryId);
      notifyListeners();

      return true;
    } on UnauthorizedException {
      _sessionExpired = true;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
