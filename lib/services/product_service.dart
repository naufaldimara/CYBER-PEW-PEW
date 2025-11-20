import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductService {
  // Resource produk di MockAPI
  static const String baseUrl = 'https://691f2887bb52a1db22c0b2e8.mockapi.io/products';

  Uri _buildUri([String? id]) {
    if (id == null) return Uri.parse(baseUrl);
    return Uri.parse('$baseUrl/$id');
  }

  Map<String, dynamic> _productPayload(Product product) {
    return {
      'name': product.name,
      'description': product.description,
      'price': product.price,
      'stock': product.stock,
      'imageUrl': product.imageUrl,
      'category': product.category,
      'unit': product.unit,
    };
  }

  Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(_buildUri());
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat produk (${response.statusCode})');
      }

      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<Product> getProductById(String id) async {
    try {
      final response = await http.get(_buildUri(id));
      if (response.statusCode != 200) {
        throw Exception('Produk tidak ditemukan (${response.statusCode})');
      }
      final Map<String, dynamic> data = jsonDecode(response.body);
      return Product.fromJson(data);
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }

  Future<Product> addProduct(Product product) async {
    try {
      final response = await http.post(
        _buildUri(),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(_productPayload(product)),
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Gagal menambahkan produk (${response.statusCode})');
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      return Product.fromJson(data);
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  Future<Product> updateProduct(String id, Product updatedProduct) async {
    try {
      final response = await http.put(
        _buildUri(id),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(_productPayload(updatedProduct)),
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal memperbarui produk (${response.statusCode})');
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      return Product.fromJson(data);
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      final response = await http.delete(_buildUri(id));
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Gagal menghapus produk (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }
}
