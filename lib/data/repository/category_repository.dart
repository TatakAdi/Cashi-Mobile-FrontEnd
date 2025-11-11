import '../models/category_model.dart';
import '../../core/services/network_client.dart';
import '../api/category.dart';
import '../../core/services/storage.service.dart';

class CategoryRepository {
  final CategoryApi api;
  final StorageService storage;

  CategoryRepository({required this.api, required this.storage});

  Future<List<CategoryModel>> getAllCategory() async {
    try {
      final result = await api.getAllCategory();

      final category = result
          .map((json) => CategoryModel.fromJson(json))
          .toList();

      return category;
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal ambil data budget: $e");
    }
  }

  // Get categories from storage first, if empty fetch from API
  Future<List<CategoryModel>> getCategoriesFromStorageOrFetch() async {
    try {
      // Try to get from storage first
      final cachedCategories = await storage.getCategories();

      if (cachedCategories.isNotEmpty) {
        return cachedCategories;
      }

      // If storage is empty, fetch from API
      final result = await api.getAllCategory();
      final categories = result
          .map((json) => CategoryModel.fromJson(json))
          .toList();

      // Save to storage for future use
      await storage.saveCategories(categories);

      return categories;
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal ambil data kategori: $e");
    }
  }

  Future<CategoryModel> getOneCategory(int id) async {
    try {
      final result = await api.getOneCategory(id);
      return CategoryModel.fromJson(result);
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal ambil data kategori: $e");
    }
  }

  Future<String> deleteCategory(int id) async {
    try {
      final result = await api.deleteCategory(id);
      final message = result['message'] ?? 'Kategori berhasil dihapus';
      return message;
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal menghapus kategori: $e");
    }
  }

  Future<String> deleteCategoryWithRelations(int id) async {
    try {
      // Untuk force delete kategori yang memiliki relasi
      // Backend harus menyediakan endpoint khusus atau query parameter
      final result = await api.deleteCategory(id);
      final message =
          result['message'] ?? 'Kategori dan relasi berhasil dihapus';
      return message;
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal menghapus kategori dengan relasi: $e");
    }
  }
}
