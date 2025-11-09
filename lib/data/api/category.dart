import '../../core/services/network_client.dart';
import 'dart:convert';

class CategoryApi {
  final NetworkClient client;
  CategoryApi(this.client);

  Future<List<dynamic>> getAllCategory() async {
    final response = await client.get("/categories/category");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] as List<dynamic>;
    } else {
      throw Exception("Gagal ambil data category: ${response.body}");
    }
  }
}
