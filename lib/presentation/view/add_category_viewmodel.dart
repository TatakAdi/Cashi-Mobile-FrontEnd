import 'package:flutter/material.dart';
import '../../data/repository/category_repository.dart';
import '../../data/api/category.dart';
import '../../core/services/network_client.dart';
import '../../core/services/storage.service.dart';

class AddCategoryViewModel extends ChangeNotifier {
  final CategoryRepository _categoryRepository;
  final StorageService _storage;

  AddCategoryViewModel(this._categoryRepository, this._storage);

  factory AddCategoryViewModel.create() {
    final storage = StorageService();
    final client = NetworkClient(storage);
    final api = CategoryApi(client);
    final repository = CategoryRepository(api: api, storage: storage);
    return AddCategoryViewModel(repository, storage);
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _selectedType = 'Income';
  String? get selectedType => _selectedType;

  void updateSelectedType(String? type) {
    _selectedType = type;
    notifyListeners();
  }

  Future<void> createCategory({
    required String categoryName,
    required String type,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final storage = StorageService();
      final client = NetworkClient(storage);
      final api = CategoryApi(client);
      await api.createCategory(categoryName, type);

      // Clear cache to force refresh on next fetch
      await _storage.saveCategories([]);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
