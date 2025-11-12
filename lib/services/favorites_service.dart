import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import '../config/app_config.dart';

class FavoritesService {
  static const String baseUrl = AppConfig.baseUrl;

  static Future<List<ProductModel>> getUserFavorites(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/favoritos/$userId')
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((product) => ProductModel.fromJson(product)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo favoritos: $e');
      return [];
    }
  }
  
  static Future<bool> addToFavorites(String userId, String productId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/favoritos'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'productId': productId
        })
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error agregando a favoritos: $e');
      return false;
    }
  }

  static Future<bool> removeFromFavorites(String userId, String productId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/v1/favoritos/$userId/$productId')
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error removiendo de favoritos: $e');
      return false;
    }
  }
}