import 'dart:convert';
import 'package:cashi_finance_app/data/models/category_model.dart';
import 'package:cashi_finance_app/data/models/user_model.dart';
import 'package:cashi_finance_app/data/models/budget_model.dart';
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

  // Save single category (for backward compatibility)
  Future<void> saveCategory(CategoryModel category) async {
    final categoryJson = jsonEncode(category.toJson());
    await _storage.write(key: 'category_data', value: categoryJson);
  }

  // Get single category (for backward compatibility)
  Future<CategoryModel?> getCategory() async {
    final categoryJson = await _storage.read(key: 'category_data');
    if (categoryJson != null) {
      final Map<String, dynamic> userMap = jsonDecode(categoryJson);
      return CategoryModel.fromJson(userMap);
    }
    return null;
  }

  // Delete single category (for backward compatibility)
  Future<void> deleteCategory() async {
    await _storage.delete(key: 'category_data');
  }

  // Save list of categories (new - for user categories)
  Future<void> saveCategories(List<CategoryModel> categories) async {
    final categoriesJson = jsonEncode(
      categories.map((cat) => cat.toJson()).toList(),
    );
    await _storage.write(key: 'user_categories', value: categoriesJson);
  }

  // Get list of categories
  Future<List<CategoryModel>> getCategories() async {
    final categoriesJson = await _storage.read(key: 'user_categories');
    if (categoriesJson != null) {
      final List<dynamic> categoriesList = jsonDecode(categoriesJson);
      return categoriesList.map((cat) => CategoryModel.fromJson(cat)).toList();
    }
    return [];
  }

  // Delete list of categories
  Future<void> deleteCategories() async {
    await _storage.delete(key: 'user_categories');
  }

  // Save list of budgets
  Future<void> saveBudgets(List<BudgetModel> budgets) async {
    final budgetsJson = jsonEncode(
      budgets.map((budget) => budget.toJson()).toList(),
    );
    await _storage.write(key: 'user_budgets', value: budgetsJson);
  }

  // Get list of budgets
  Future<List<BudgetModel>> getBudgets() async {
    final budgetsJson = await _storage.read(key: 'user_budgets');
    if (budgetsJson != null) {
      final List<dynamic> budgetsList = jsonDecode(budgetsJson);
      return budgetsList.map((budget) => BudgetModel.fromJson(budget)).toList();
    }
    return [];
  }

  // Delete list of budgets
  Future<void> deleteBudgets() async {
    await _storage.delete(key: 'user_budgets');
  }
}
