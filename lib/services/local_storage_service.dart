import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _productsKey = 'local_products';
  static const String _cartsKey = 'local_carts';
  static const String _usersKey = 'local_users';
  static const String _nextProductIdKey = 'next_product_id';
  static const String _nextCartIdKey = 'next_cart_id';
  static const String _nextUserIdKey = 'next_user_id';
  static const String _deletedProductIdsKey = 'deleted_product_ids';
  static const String _deletedCartIdsKey = 'deleted_cart_ids';
  static const String _deletedUserIdsKey = 'deleted_user_ids';

  // Productos
  Future<List<Map<String, dynamic>>> getLocalProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final productsJson = prefs.getString(_productsKey);
    if (productsJson == null) return [];
    final List<dynamic> productsList = jsonDecode(productsJson);
    return productsList.map((p) => p as Map<String, dynamic>).toList();
  }

  Future<void> saveLocalProduct(Map<String, dynamic> product) async {
    final prefs = await SharedPreferences.getInstance();
    final products = await getLocalProducts();
    
    // Si el producto ya existe (mismo ID), actualizarlo
    final index = products.indexWhere((p) => p['id'] == product['id']);
    if (index >= 0) {
      products[index] = product;
    } else {
      products.add(product);
    }
    
    await prefs.setString(_productsKey, jsonEncode(products));
  }

  Future<void> deleteLocalProduct(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final products = await getLocalProducts();
    products.removeWhere((p) => p['id'] == id);
    await prefs.setString(_productsKey, jsonEncode(products));
    
    // Guardar ID eliminado para filtrarlo de la API
    final deletedIds = await getDeletedProductIds();
    if (!deletedIds.contains(id)) {
      deletedIds.add(id);
      await prefs.setString(_deletedProductIdsKey, jsonEncode(deletedIds));
    }
  }

  Future<List<int>> getDeletedProductIds() async {
    final prefs = await SharedPreferences.getInstance();
    final deletedJson = prefs.getString(_deletedProductIdsKey);
    if (deletedJson == null) return [];
    final List<dynamic> deletedList = jsonDecode(deletedJson);
    return deletedList.map((id) => id as int).toList();
  }

  Future<int> getNextProductId() async {
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getInt(_nextProductIdKey) ?? 10000; // Empezar desde 10000 para evitar conflictos
    await prefs.setInt(_nextProductIdKey, currentId + 1);
    return currentId;
  }

  // Carritos
  Future<List<Map<String, dynamic>>> getLocalCarts() async {
    final prefs = await SharedPreferences.getInstance();
    final cartsJson = prefs.getString(_cartsKey);
    if (cartsJson == null) return [];
    final List<dynamic> cartsList = jsonDecode(cartsJson);
    return cartsList.map((c) => c as Map<String, dynamic>).toList();
  }

  Future<void> saveLocalCart(Map<String, dynamic> cart) async {
    final prefs = await SharedPreferences.getInstance();
    final carts = await getLocalCarts();
    
    // Si el carrito ya existe (mismo ID), actualizarlo
    final index = carts.indexWhere((c) => c['id'] == cart['id']);
    if (index >= 0) {
      carts[index] = cart;
    } else {
      carts.add(cart);
    }
    
    await prefs.setString(_cartsKey, jsonEncode(carts));
  }

  Future<void> deleteLocalCart(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final carts = await getLocalCarts();
    carts.removeWhere((c) => c['id'] == id);
    await prefs.setString(_cartsKey, jsonEncode(carts));
    
    // Guardar ID eliminado para filtrarlo de la API
    final deletedIds = await getDeletedCartIds();
    if (!deletedIds.contains(id)) {
      deletedIds.add(id);
      await prefs.setString(_deletedCartIdsKey, jsonEncode(deletedIds));
    }
  }

  Future<List<int>> getDeletedCartIds() async {
    final prefs = await SharedPreferences.getInstance();
    final deletedJson = prefs.getString(_deletedCartIdsKey);
    if (deletedJson == null) return [];
    final List<dynamic> deletedList = jsonDecode(deletedJson);
    return deletedList.map((id) => id as int).toList();
  }

  Future<int> getNextCartId() async {
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getInt(_nextCartIdKey) ?? 10000;
    await prefs.setInt(_nextCartIdKey, currentId + 1);
    return currentId;
  }

  // Usuarios
  Future<List<Map<String, dynamic>>> getLocalUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return [];
    final List<dynamic> usersList = jsonDecode(usersJson);
    return usersList.map((u) => u as Map<String, dynamic>).toList();
  }

  Future<void> saveLocalUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getLocalUsers();
    
    // Si el usuario ya existe (mismo ID), actualizarlo
    final index = users.indexWhere((u) => u['id'] == user['id']);
    if (index >= 0) {
      users[index] = user;
    } else {
      users.add(user);
    }
    
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<void> deleteLocalUser(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getLocalUsers();
    users.removeWhere((u) => u['id'] == id);
    await prefs.setString(_usersKey, jsonEncode(users));
    
    // Guardar ID eliminado para filtrarlo de la API
    final deletedIds = await getDeletedUserIds();
    if (!deletedIds.contains(id)) {
      deletedIds.add(id);
      await prefs.setString(_deletedUserIdsKey, jsonEncode(deletedIds));
    }
  }

  Future<List<int>> getDeletedUserIds() async {
    final prefs = await SharedPreferences.getInstance();
    final deletedJson = prefs.getString(_deletedUserIdsKey);
    if (deletedJson == null) return [];
    final List<dynamic> deletedList = jsonDecode(deletedJson);
    return deletedList.map((id) => id as int).toList();
  }

  Future<int> getNextUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getInt(_nextUserIdKey) ?? 10000;
    await prefs.setInt(_nextUserIdKey, currentId + 1);
    return currentId;
  }
}

