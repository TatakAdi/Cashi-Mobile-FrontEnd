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

  Future<UserModel> getUser() async {
    final result = await api.getUser();
    final userJson = result['data'];
    return UserModel.fromJson(userJson);
  }

  Future<void> logout() async {
    await storage.deleteToken();
  }
}
