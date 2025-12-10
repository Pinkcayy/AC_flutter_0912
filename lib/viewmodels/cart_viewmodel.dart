import 'package:flutter/foundation.dart';
import '../models/cart.dart';
import '../services/cart_service.dart';

class CartViewModel extends ChangeNotifier {
  final CartService _cartService = CartService();

  bool _cargando = false;
  String? _error;
  List<Cart> _carts = [];

  bool get cargando => _cargando;
  String? get error => _error;
  List<Cart> get carts => _carts;

  Future<void> fetchCarts() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _carts = await _cartService.getCarts();
      _cargando = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> crearCart(Cart cart) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.createCart(cart);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar carritos en segundo plano
      try {
        await fetchCarts();
      } catch (e) {
        // Si falla la recarga, no afecta la operación exitosa
      }
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> actualizarCart(int id, Cart cart) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.updateCart(id, cart);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar carritos en segundo plano
      try {
        await fetchCarts();
      } catch (e) {
        // Si falla la recarga, no afecta la operación exitosa
      }
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> eliminarCart(int id) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.deleteCart(id);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar carritos en segundo plano
      try {
        await fetchCarts();
      } catch (e) {
        // Si falla la recarga, no afecta la operación exitosa
      }
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }
}

