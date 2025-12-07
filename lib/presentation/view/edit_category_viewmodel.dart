import 'package:flutter/material.dart';
import '../../data/api/category.dart';
import '../../core/services/network_client.dart';
import '../../core/services/storage.service.dart';

class EditCategoryViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isFetchingData = false;
  bool get isFetchingData => _isFetchingData;

  String? _selectedType;
  String? get selectedType => _selectedType;

  String _categoryName = '';
  String get categoryName => _categoryName;

  Future<void> fetchCategoryById(int id) async {
    _isFetchingData = true;
    notifyListeners();

    try {
      final storage = StorageService();
      final client = NetworkClient(storage);
      final api = CategoryApi(client);
      final data = await api.getOneCategory(id);

      _categoryName = data['categoryName'];
      _selectedType = data['type'];
    } catch (e) {
      rethrow;
    } finally {
      _isFetchingData = false;
      notifyListeners();
    }
  }

  void updateSelectedType(String? type) {
    _selectedType = type;
    notifyListeners();
  }

  Future<void> editCategory({
    required int id,
    required String categoryName,
    required String type,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final storage = StorageService();
      final client = NetworkClient(storage);
      final api = CategoryApi(client);
      await api.editCategory(id, categoryName, type);

      // Clear cache to force refresh on next fetch
      await storage.saveCategories([]);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
