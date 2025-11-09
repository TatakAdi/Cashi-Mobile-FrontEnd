import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import './storage.service.dart';

class NetworkClient {
  final http.Client _client = http.Client();
  final StorageService storage;

  NetworkClient(this.storage);

  Future<http.Response> get(String path) async {
    final token = await storage.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await _client.get(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: headers,
    );

    _handleUnauthorized(response);
    return response;
  }

  Future<http.Response> post(String path, {Map<String, dynamic>? body}) async {
    final token = await storage.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );

    _handleUnauthorized(response);
    return response;
  }

  Future<http.Response> put(String path, {Map<String, dynamic>? body}) async {
    final token = await storage.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await _client.put(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );

    _handleUnauthorized(response);
    return response;
  }

  Future<http.Response> delete(String path) async {
    final token = await storage.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await _client.delete(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: headers,
    );

    _handleUnauthorized(response);
    return response;
  }

  void _handleUnauthorized(http.Response response) {
    if (response.statusCode == 401) {
      // Handle unauthorized access, e.g., by clearing the token
      storage.deleteToken();
      storage.deleteUser();
      // Optionally, notify the app to redirect to the login screen
      throw Exception("Unauthorized: Please log in again.");
    }
  }
}

class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);

  @override
  String toString() => message;
}
