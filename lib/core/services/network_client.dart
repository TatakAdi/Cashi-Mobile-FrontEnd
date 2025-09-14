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
    return _client.get(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: headers,
    );
  }

  Future<http.Response> post(String path, {Map<String, dynamic>? body}) async {
    final token = await storage.getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
  }
}
