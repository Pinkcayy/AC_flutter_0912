import 'dart:convert';
import '../models/cart.dart';
import 'api_service.dart';

class CartService {
  final ApiService _apiService = ApiService();

  Future<List<Cart>> getCarts() async {
    final response = await _apiService.get('/carts');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Cart.fromJson(json as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Error al obtener carritos: ${response.statusCode}');
    }
  }

  Future<Cart> getCart(int id) async {
    final response = await _apiService.get('/carts/$id');
    if (response.statusCode == 200) {
      return Cart.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al obtener carrito: ${response.statusCode}');
    }
  }

  Future<Cart> createCart(Cart cart) async {
    final response = await _apiService.post('/carts', cart.toJson());
    if (response.statusCode == 200) {
      return Cart.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al crear carrito: ${response.statusCode}');
    }
  }

  Future<Cart> updateCart(int id, Cart cart) async {
    final response = await _apiService.put('/carts/$id', cart.toJson());
    if (response.statusCode == 200) {
      return Cart.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al actualizar carrito: ${response.statusCode}');
    }
  }

  Future<void> deleteCart(int id) async {
    final response = await _apiService.delete('/carts/$id');
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar carrito: ${response.statusCode}');
    }
  }
}

