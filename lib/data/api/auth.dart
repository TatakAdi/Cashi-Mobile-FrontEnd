import 'dart:convert';
import '../../core/services/network_client.dart';

class AuthApi {
  final NetworkClient client;
  AuthApi(this.client);

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await client.post(
      "/auth/login",
      body: {"email": email, "password": password},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Login gagal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> register(
    String fullname,
    String email,
    String password,
  ) async {
    final response = await client.post(
      "/auth/register",
      body: {"fullname": fullname, "email": email, "password": password},
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Regiterasi akun gagal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> getUser() async {
    final response = await client.get("/auth/user");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Gagal ambil data user: ${response.body}");
    }
  }
}
