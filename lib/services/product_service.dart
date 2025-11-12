import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import 'base_service.dart';

class ProductService {
  // Caché estático para productos
  static List<ProductModel>? _cachedProducts;
  static DateTime? _lastProductsFetch;
  static const Duration _cacheTimeout = Duration(minutes: 3);

  static Future<List<ProductModel>> getAllProducts() async {
    // Verificar caché
    if (_cachedProducts != null && 
        _lastProductsFetch != null && 
        DateTime.now().difference(_lastProductsFetch!) < _cacheTimeout) {
      return _cachedProducts!;
    }

    try {
      final response = await BaseService.get('/api/v1/productos');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final products = data.map((product) => ProductModel.fromJson(product)).toList();
        
        // Guardar en caché
        _cachedProducts = products;
        _lastProductsFetch = DateTime.now();
        
        return products;
      }
      return _cachedProducts ?? [];
    } catch (e) {
      print('Error obteniendo productos: $e');
      return _cachedProducts ?? [];
    }
  }

  static Future<Map<String, List<ProductModel>>> getProductsByCategory() async {
    try {
      final products = await getAllProducts();
      
      if (products.isEmpty) {
        return {};
      }

      final Map<String, List<ProductModel>> categorizedProducts = {};
      final List<ProductModel> sinCategoria = [];

      // Optimizar agrupación
      for (var producto in products) {
        if (producto.categoriaId != null && producto.categoriaId!.isNotEmpty) {
          final categoryKey = producto.categoriaId!;
          categorizedProducts.putIfAbsent(categoryKey, () => []).add(producto);
        } else {
          sinCategoria.add(producto);
        }
      }

      if (sinCategoria.isNotEmpty) {
        categorizedProducts['sin_categoria'] = sinCategoria;
      }

      return categorizedProducts;
    } catch (e) {
      print('Error categorizando productos: $e');
      return {};
    }
  }

  // Método para limpiar caché
  static void clearCache() {
    _cachedProducts = null;
    _lastProductsFetch = null;
  }
}