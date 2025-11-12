import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_service.dart';
import 'session_service.dart';

class FacturaService {
  static Future<List<Map<String, dynamic>>> getFacturas() async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user == null) return [];

      final response = await BaseService.get('/api/v1/facturas/${user.id}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> createFactura({
    required String razonSocial,
    required String nit,
    required String telefono,
    required String email,
    bool esPrincipal = false,
  }) async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user == null) return false;

      final response = await BaseService.post(
        '/api/v1/facturas',
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': user.id,
          'razon_social': razonSocial,
          'nit': nit,
          'telefono': telefono,
          'email': email,
          'es_principal': esPrincipal,
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> updateFactura({
    required String facturaId,
    required String razonSocial,
    required String nit,
    required String telefono,
    required String email,
    bool esPrincipal = false,
  }) async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user == null) return false;

      final response = await BaseService.put(
        '/api/v1/facturas/$facturaId',
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': user.id,
          'razon_social': razonSocial,
          'nit': nit,
          'telefono': telefono,
          'email': email,
          'es_principal': esPrincipal,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> deleteFactura(String facturaId) async {
    try {
      final response = await BaseService.delete('/api/v1/facturas/$facturaId');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}