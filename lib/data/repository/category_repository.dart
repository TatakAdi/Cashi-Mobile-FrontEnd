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
}
