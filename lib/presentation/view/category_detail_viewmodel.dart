import 'package:flutter/material.dart';
import '../../data/models/category_model.dart';
import '../../data/repository/category_repository.dart';
import '../../core/services/network_client.dart';

class CategoryDetailViewmodel extends ChangeNotifier {
  final CategoryRepository _categoryRepository;

  CategoryDetailViewmodel(this._categoryRepository);

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  CategoryModel? _category;
  CategoryModel? get category => _category;

  bool _sessionExpired = false;
  bool get sessionExpired => _sessionExpired;

  bool _deleteSuccess = false;
  bool get deleteSuccess => _deleteSuccess;

  Future<void> fetchCategoryDetail(int categoryId) async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _categoryRepository.getOneCategory(categoryId);
      _category = data;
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

  Future<bool> deleteCategory(int categoryId) async {
    try {
      await _categoryRepository.deleteCategory(categoryId);
      _deleteSuccess = true;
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

  Future<bool> deleteCategoryWithRelations(int categoryId) async {
    try {
      // Untuk penghapusan kategori yang terikat dengan transaksi/budget
      // Backend harus menangani cascade delete atau memberikan opsi force delete
      await _categoryRepository.deleteCategoryWithRelations(categoryId);
      _deleteSuccess = true;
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
