import 'package:cashi_finance_app/core/services/network_client.dart';

import '../api/auth.dart';
import '../models/user_model.dart';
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
    return user;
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
  }
}
