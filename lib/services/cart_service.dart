import 'dart:convert';
import '../models/cart.dart';
import 'api_service.dart';
import 'local_storage_service.dart';

class CartService {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();

  Future<List<Cart>> getCarts() async {
    // Obtener carritos de la API
    List<Cart> apiCarts = [];
    try {
      final response = await _apiService.get('/carts');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        apiCarts = data
            .map((json) => Cart.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // Si falla la API, continuar con carritos locales
    }

    // Obtener carritos locales
    final localCartsData = await _localStorage.getLocalCarts();
    final localCarts = localCartsData
        .map((json) => Cart.fromJson(json as Map<String, dynamic>))
        .toList();

    // Obtener IDs eliminados
    final deletedIds = await _localStorage.getDeletedCartIds();

    // Filtrar carritos de la API que fueron eliminados localmente
    apiCarts = apiCarts.where((c) => !deletedIds.contains(c.id)).toList();

    // Combinar: carritos de API + carritos locales
    // Si un carrito local tiene el mismo ID que uno de la API, usar el local (tiene prioridad)
    final Map<int, Cart> combinedCarts = {};
    
    // Primero agregar carritos de la API
    for (var cart in apiCarts) {
      combinedCarts[cart.id] = cart;
    }
    
    // Luego agregar/sobrescribir con carritos locales
    for (var cart in localCarts) {
      combinedCarts[cart.id] = cart;
    }

    return combinedCarts.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  Future<Cart> getCart(int id) async {
    // Verificar si fue eliminado
    final deletedIds = await _localStorage.getDeletedCartIds();
    if (deletedIds.contains(id)) {
      throw Exception('Carrito eliminado');
    }

    // Primero buscar en carritos locales
    final localCartsData = await _localStorage.getLocalCarts();
    try {
      final localCartData = localCartsData.firstWhere(
        (c) => c['id'] == id,
      );
      return Cart.fromJson(localCartData);
    } catch (e) {
      // Si no está en local, buscar en la API
      final response = await _apiService.get('/carts/$id');
      if (response.statusCode == 200) {
        return Cart.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      } else {
        throw Exception('Error al obtener carrito: ${response.statusCode}');
      }
    }
  }

  Future<Cart> createCart(Cart cart) async {
    // Asignar ID si no tiene uno válido
    int cartId = cart.id;
    if (cartId == 0) {
      cartId = await _localStorage.getNextCartId();
    }

    // Crear carrito con ID asignado
    final newCart = Cart(
      id: cartId,
      userId: cart.userId,
      date: cart.date,
      products: cart.products,
    );

    // Guardar localmente
    await _localStorage.saveLocalCart(newCart.toJson());

    return newCart;
  }

  Future<Cart> updateCart(int id, Cart cart) async {
    // Actualizar carrito localmente
    final updatedCart = Cart(
      id: id,
      userId: cart.userId,
      date: cart.date,
      products: cart.products,
    );

    await _localStorage.saveLocalCart(updatedCart.toJson());

    return updatedCart;
  }

  Future<void> deleteCart(int id) async {
    // Eliminar localmente
    await _localStorage.deleteLocalCart(id);
  }
}

