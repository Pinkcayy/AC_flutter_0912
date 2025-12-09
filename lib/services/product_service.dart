import 'dart:convert';
import '../models/product.dart';
import 'api_service.dart';

class ProductService {
  final ApiService _apiService = ApiService();

  Future<List<Product>> getProducts() async {
    final response = await _apiService.get('/products');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Error al obtener productos: ${response.statusCode}');
    }
  }

  Future<Product> getProduct(int id) async {
    final response = await _apiService.get('/products/$id');
    if (response.statusCode == 200) {
      return Product.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al obtener producto: ${response.statusCode}');
    }
  }

  Future<Product> createProduct(Product product) async {
    final response = await _apiService.post('/products', product.toJson());
    if (response.statusCode == 200) {
      return Product.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al crear producto: ${response.statusCode}');
    }
  }

  Future<Product> updateProduct(int id, Product product) async {
    final response = await _apiService.put('/products/$id', product.toJson());
    if (response.statusCode == 200) {
      return Product.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al actualizar producto: ${response.statusCode}');
    }
  }

  Future<void> deleteProduct(int id) async {
    final response = await _apiService.delete('/products/$id');
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar producto: ${response.statusCode}');
    }
  }
}

