import '../../../models/product_model.dart';
import '../../../services/product_service.dart';

// Caché simple para productos
Map<String, List<ProductModel>>? _cachedProductos;
DateTime? _lastFetch;
const Duration _cacheTimeout = Duration(minutes: 5);

Future<Map<String, List<ProductModel>>> fetchProductos() async {
  // Verificar si tenemos caché válido
  if (_cachedProductos != null && 
      _lastFetch != null && 
      DateTime.now().difference(_lastFetch!) < _cacheTimeout) {
    print('Usando productos desde caché');
    return _cachedProductos!;
  }
  
  print('Cargando productos desde API...');
  
  try {
    final productos = await ProductService.getProductsByCategory();
    
    // Guardar en caché
    _cachedProductos = productos;
    _lastFetch = DateTime.now();
    
    print('Productos cargados y guardados en caché: ${productos.keys.length} categorías');
    return productos;
  } catch (e) {
    print('Error obteniendo productos: $e');
    // Si hay error pero tenemos caché, usarlo
    if (_cachedProductos != null) {
      print('Usando caché por error de red');
      return _cachedProductos!;
    }
    throw Exception('Failed to load productos: $e');
  }
}

// Función para limpiar caché si es necesario
void clearProductCache() {
  _cachedProductos = null;
  _lastFetch = null;
}