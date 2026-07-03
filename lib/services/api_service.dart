import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiService {
  // 1. GET ALL DATA (Read)
  Future<List<dynamic>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/items'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Gagal memuat data dari server');
      }
    } catch (e) {
      throw Exception('Error Koneksi: $e');
    }
  }

  // 2. POST DATA (Create) -> Ini yang bikin error tadi karena belum didefinisikan
  Future<bool> addProduct(String name, String description) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/items'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "description": description}),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Add Product Error: $e");
      return false;
    }
  }

  // 3. PUT DATA (Update)
  Future<bool> updateProduct(int id, String name, String description) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/items/$id'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "description": description}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Update Product Error: $e");
      return false;
    }
  }

  // 4. DELETE DATA (Delete)
  Future<bool> deleteProduct(int id) async {
    try {
      final response = await http.delete(Uri.parse('${ApiConfig.baseUrl}/items/$id'));
      return response.statusCode == 200;
    } catch (e) {
      print("Delete Product Error: $e");
      return false;
    }
  }
}