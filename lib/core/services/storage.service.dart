import 'dart:convert';
import 'package:cashi_finance_app/data/models/category_model.dart';
import 'package:cashi_finance_app/data/models/user_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }

  Future<void> saveUser(UserModel user) async {
    final userJson = jsonEncode(user.toJson());
    await _storage.write(key: 'user_data', value: userJson);
  }

  Future<UserModel?> getUser() async {
    final userJson = await _storage.read(key: 'user_data');
    if (userJson != null) {
      final Map<String, dynamic> userMap = jsonDecode(userJson);
      return UserModel.fromJson(userMap);
    }
    return null;
  }

  Future<void> deleteUser() async {
    await _storage.delete(key: 'user_data');
  }

  Future<void> saveCategory(CategoryModel category) async {
    final categoryJson = jsonEncode(category.toJson());
    await _storage.write(key: 'category_data', value: categoryJson);
  }

  Future<CategoryModel?> getCategory() async {
    final categoryJson = await _storage.read(key: 'category_data');
    if (categoryJson != null) {
      final Map<String, dynamic> userMap = jsonDecode(categoryJson);
      return CategoryModel.fromJson(userMap);
    }
    return null;
  }

  Future<void> deleteCategory() async {
    await _storage.delete(key: 'category_data');
  }
}
