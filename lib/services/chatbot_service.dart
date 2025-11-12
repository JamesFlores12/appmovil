import 'dart:convert';
import 'package:http/http.dart' as http;
import 'session_service.dart';
import 'base_service.dart';

class ChatbotService {

  static Future<Map<String, dynamic>> sendMessage(String message) async {
    try {
      final user = await SessionService.getCurrentUser();
      
      final response = await BaseService.post(
        '/api/v1/chatbot/message',
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': message,
          'userId': user?.id,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'response': 'Error al procesar tu mensaje', 'intent': 'error'};
    } catch (e) {
      return {'response': 'No pude conectar con el servidor', 'intent': 'error'};
    }
  }

  static Future<Map<String, dynamic>> confirmAddToCart(String productId, int quantity) async {
    try {
      final user = await SessionService.getCurrentUser();
      
      final response = await BaseService.post(
        '/api/v1/chatbot/confirm-cart',
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'productId': productId,
          'quantity': quantity,
          'userId': user?.id,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'response': 'Error al agregar al carrito'};
    } catch (e) {
      return {'response': 'No pude conectar con el servidor'};
    }
  }

  static Future<List<Map<String, dynamic>>> getProducts() async {
    try {
      final response = await BaseService.get('/api/v1/productos');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}