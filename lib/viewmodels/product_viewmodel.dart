import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductService _productService = ProductService();

  bool _cargando = false;
  String? _error;
  List<Product> _productos = [];

  bool get cargando => _cargando;
  String? get error => _error;
  List<Product> get productos => _productos;

  Future<void> fetchProductos() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _productos = await _productService.getProducts();
      _cargando = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> crearProducto(Product product) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _productService.createProduct(product);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar productos en segundo plano
      try {
        await fetchProductos();
      } catch (e) {
        // Si falla la recarga, no afecta la operación exitosa
      }
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> actualizarProducto(int id, Product product) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _productService.updateProduct(id, product);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar productos en segundo plano
      try {
        await fetchProductos();
      } catch (e) {
        // Si falla la recarga, no afecta la operación exitosa
      }
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> eliminarProducto(int id) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _productService.deleteProduct(id);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar productos en segundo plano
      try {
        await fetchProductos();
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

