import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/carrito_model.dart';
import '../models/product_model.dart';

class CarritoService {
  static const String _carritoKey = 'carrito_items';
  
  static Future<CarritoModel> getCarrito(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final carritoJson = prefs.getString('${_carritoKey}_$userId');
      
      if (carritoJson != null) {
        final carritoMap = jsonDecode(carritoJson);
        return CarritoModel.fromJson(carritoMap);
      }
      
      return CarritoModel(userId: userId, items: []);
    } catch (e) {
      print('Error obteniendo carrito: $e');
      return CarritoModel(userId: userId, items: []);
    }
  }

  static Future<bool> addToCarrito(String userId, ProductModel producto, int cantidad) async {
    try {
      final carrito = await getCarrito(userId);
      
      final existingIndex = carrito.items.indexWhere((item) => item.productoId == producto.id);
      
      if (existingIndex >= 0) {
        carrito.items[existingIndex] = CarritoItem(
          productoId: producto.id!,
          producto: producto,
          cantidad: carrito.items[existingIndex].cantidad + cantidad,
          precio: producto.precio,
        );
      } else {
        carrito.items.add(CarritoItem(
          productoId: producto.id!,
          producto: producto,
          cantidad: cantidad,
          precio: producto.precio,
        ));
      }
      
      return await _saveCarrito(userId, carrito);
    } catch (e) {
      print('Error agregando al carrito: $e');
      return false;
    }
  }

  static Future<bool> updateQuantity(String userId, String productoId, int cantidad) async {
    try {
      final carrito = await getCarrito(userId);
      
      if (cantidad <= 0) {
        carrito.items.removeWhere((item) => item.productoId == productoId);
      } else {
        final index = carrito.items.indexWhere((item) => item.productoId == productoId);
        if (index >= 0) {
          carrito.items[index] = CarritoItem(
            productoId: carrito.items[index].productoId,
            producto: carrito.items[index].producto,
            cantidad: cantidad,
            precio: carrito.items[index].precio,
          );
        }
      }
      
      return await _saveCarrito(userId, carrito);
    } catch (e) {
      print('Error actualizando cantidad: $e');
      return false;
    }
  }

  static Future<bool> removeFromCarrito(String userId, String productoId) async {
    try {
      final carrito = await getCarrito(userId);
      carrito.items.removeWhere((item) => item.productoId == productoId);
      return await _saveCarrito(userId, carrito);
    } catch (e) {
      print('Error removiendo del carrito: $e');
      return false;
    }
  }

  static Future<bool> clearCarrito(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove('${_carritoKey}_$userId');
    } catch (e) {
      print('Error limpiando carrito: $e');
      return false;
    }
  }

  static Future<bool> _saveCarrito(String userId, CarritoModel carrito) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final carritoJson = jsonEncode(carrito.toJson());
      return await prefs.setString('${_carritoKey}_$userId', carritoJson);
    } catch (e) {
      print('Error guardando carrito: $e');
      return false;
    }
  }
}