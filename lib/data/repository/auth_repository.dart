import '../api/auth.dart';
import '../models/user_model.dart';
import '../../core/services/storage.service.dart';

class AuthRepository {
  final AuthApi api;
  final StorageService storage;

  AuthRepository({required this.api, required this.storage});

  Future<UserModel> login(String email, String password) async {
    final result = await api.login(email, password);
    final token = result['token'];
    final userJson = result['user'];

    await storage.saveToken(token);

    return UserModel.fromJson(userJson);
  }

  Future<UserModel> getUser() async {
    final result = await api.getUser();
    return UserModel.fromJson(result);
  }

  Future<void> logout() async {
    await storage.deleteToken();
  }
}
