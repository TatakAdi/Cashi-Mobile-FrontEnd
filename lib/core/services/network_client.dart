import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import './storage.service.dart';

class NetworkClient {
  late http.Client _client;
  final StorageService storage;

  NetworkClient(this.storage) {
    _client = http.Client();
  }

  Future<http.Response> get(String path) async {
    try {
      final token = await storage.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
      final response = await _client
          .get(Uri.parse('${AppConfig.apiBaseUrl}$path'), headers: headers)
          .timeout(Duration(seconds: AppConfig.timeoutSeconds));

      _handleUnauthorized(response);
      return response;
    } on SocketException catch (e) {
      throw Exception('Tidak ada koneksi internet: ${e.message}');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
  }

  Future<http.Response> post(String path, {Map<String, dynamic>? body}) async {
    try {
      final token = await storage.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
      final response = await _client
          .post(
            Uri.parse('${AppConfig.apiBaseUrl}$path'),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(Duration(seconds: AppConfig.timeoutSeconds));

      _handleUnauthorized(response);
      return response;
    } on SocketException catch (e) {
      throw Exception('Tidak ada koneksi internet: ${e.message}');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
  }

  Future<http.Response> put(String path, {Map<String, dynamic>? body}) async {
    try {
      final token = await storage.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
      final response = await _client
          .put(
            Uri.parse('${AppConfig.apiBaseUrl}$path'),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(Duration(seconds: AppConfig.timeoutSeconds));

      _handleUnauthorized(response);
      return response;
    } on SocketException catch (e) {
      throw Exception('Tidak ada koneksi internet: ${e.message}');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
  }

  Future<http.Response> delete(String path) async {
    try {
      final token = await storage.getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
      final response = await _client
          .delete(Uri.parse('${AppConfig.apiBaseUrl}$path'), headers: headers)
          .timeout(Duration(seconds: AppConfig.timeoutSeconds));

      _handleUnauthorized(response);
      return response;
    } on SocketException catch (e) {
      throw Exception('Tidak ada koneksi internet: ${e.message}');
    } on TimeoutException {
      throw Exception('Koneksi timeout. Silakan coba lagi.');
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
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
