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
