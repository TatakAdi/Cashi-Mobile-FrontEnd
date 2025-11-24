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

  Future<Map<String, dynamic>> getOneCategory(int id) async {
    final response = await client.get("/categories/category/$id");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'];
    } else {
      throw Exception("Gagal ambil data category: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> createCategory(
    String categoryName,
    String type,
  ) async {
    final response = await client.post(
      "/categories/category",
      body: {"categoryName": categoryName, "type": type},
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Pembuatan kategory gagal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> editCategory(
    int id,
    String? categoryName,
    String? type,
  ) async {
    final response = await client.put(
      "/categories/category/$id",
      body: {"categoryName": categoryName, "type": type},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Edit kategory gagal: ${response.body}");
    }
  }

  Future<Map<String, dynamic>> deleteCategory(int id) async {
    final response = await client.delete("/categories/category/$id");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Penghapusan kategori gagal: ${response.body}");
    }
  }
}
