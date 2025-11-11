import 'package:cashi_finance_app/core/services/network_client.dart';

import '../api/auth.dart';
import '../api/category.dart';
import '../models/user_model.dart';
import '../models/category_model.dart';
import '../../core/services/storage.service.dart';

class AuthRepository {
  final AuthApi api;
  final StorageService storage;

  AuthRepository({required this.api, required this.storage});

  Future<UserModel> login(String email, String password) async {
    final result = await api.login(email, password);
    final token = result['access_token'];

    await storage.saveToken(token);

    final user = await getUser();

    // Fetch and save user categories after successful login
    await _fetchAndSaveCategories();

    return user;
  }

  // Private method to fetch and save categories
  Future<void> _fetchAndSaveCategories() async {
    try {
      // Create CategoryApi instance to fetch categories
      final client = NetworkClient(storage);
      final categoryApi = CategoryApi(client);

      // Fetch all categories
      final categoriesData = await categoryApi.getAllCategory();

      // Convert to CategoryModel list
      final categories = categoriesData
          .map((json) => CategoryModel.fromJson(json))
          .toList();

      // Save to storage
      await storage.saveCategories(categories);
    } catch (e) {
      // If category fetch fails, just log it but don't fail the login
      print('Warning: Failed to fetch categories: $e');
      // User can still login, categories will be fetched when needed
    }
  }

  Future<String> register(
    String fullname,
    String email,
    String password,
  ) async {
    final result = await api.register(fullname, email, password);

    return result['message'] ?? "Registerasi berhasil";
  }

  Future<UserModel> getUser() async {
    try {
      final localUser = await storage.getUser();
      if (localUser != null) return localUser;

      final result = await api.getUser();
      final userJson = result['data'];
      final user = UserModel.fromJson(userJson);

      await storage.saveUser(user);

      return user;
    } on UnauthorizedException {
      rethrow;
    } catch (e) {
      throw Exception("Gagal ambil data user: $e");
    }
  }

  Future<void> logout() async {
    await storage.deleteToken();
    await storage.deleteUser();
    await storage.deleteCategories(); // Also delete cached categories
  }
}
