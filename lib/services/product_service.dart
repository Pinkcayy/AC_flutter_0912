import 'dart:convert';
import '../models/product.dart';
import 'api_service.dart';
import 'local_storage_service.dart';

class ProductService {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();

  Future<List<Product>> getProducts() async {
    // Obtener productos de la API
    List<Product> apiProducts = [];
    try {
      final response = await _apiService.get('/products');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        apiProducts = data
            .map((json) => Product.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // Si falla la API, continuar con productos locales
    }

    // Obtener productos locales
    final localProductsData = await _localStorage.getLocalProducts();
    final localProducts = localProductsData
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();

    // Obtener IDs eliminados
    final deletedIds = await _localStorage.getDeletedProductIds();

    // Filtrar productos de la API que fueron eliminados localmente
    apiProducts = apiProducts.where((p) => !deletedIds.contains(p.id)).toList();

    // Combinar: productos de API + productos locales
    // Si un producto local tiene el mismo ID que uno de la API, usar el local (tiene prioridad)
    final Map<int, Product> combinedProducts = {};
    
    // Primero agregar productos de la API
    for (var product in apiProducts) {
      combinedProducts[product.id] = product;
    }
    
    // Luego agregar/sobrescribir con productos locales
    for (var product in localProducts) {
      combinedProducts[product.id] = product;
    }

    return combinedProducts.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  Future<Product> getProduct(int id) async {
    // Verificar si fue eliminado
    final deletedIds = await _localStorage.getDeletedProductIds();
    if (deletedIds.contains(id)) {
      throw Exception('Producto eliminado');
    }

    // Primero buscar en productos locales
    final localProductsData = await _localStorage.getLocalProducts();
    try {
      final localProductData = localProductsData.firstWhere(
        (p) => p['id'] == id,
      );
      return Product.fromJson(localProductData);
    } catch (e) {
      // Si no está en local, buscar en la API
      final response = await _apiService.get('/products/$id');
      if (response.statusCode == 200) {
        return Product.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      } else {
        throw Exception('Error al obtener producto: ${response.statusCode}');
      }
    }
  }

  Future<Product> createProduct(Product product) async {
    // Asignar ID si no tiene uno válido
    int productId = product.id;
    if (productId == 0) {
      productId = await _localStorage.getNextProductId();
    }

    // Crear producto con ID asignado
    final newProduct = Product(
      id: productId,
      title: product.title,
      price: product.price,
      description: product.description,
      category: product.category,
      image: product.image,
      rating: product.rating,
    );

    // Guardar localmente
    await _localStorage.saveLocalProduct(newProduct.toJson());

    return newProduct;
  }

  Future<Product> updateProduct(int id, Product product) async {
    // Actualizar producto localmente
    final updatedProduct = Product(
      id: id,
      title: product.title,
      price: product.price,
      description: product.description,
      category: product.category,
      image: product.image,
      rating: product.rating,
    );

    await _localStorage.saveLocalProduct(updatedProduct.toJson());

    return updatedProduct;
  }

  Future<void> deleteProduct(int id) async {
    // Eliminar localmente
    await _localStorage.deleteLocalProduct(id);
  }
}

