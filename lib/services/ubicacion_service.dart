import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ubicacion_model.dart';
import '../config/app_config.dart';

class UbicacionService {
  static const String baseUrl = AppConfig.baseUrl;

  static Future<List<UbicacionModel>> getUserUbicaciones(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/ubicaciones/$userId')
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((ubicacion) => UbicacionModel.fromJson(ubicacion)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo ubicaciones: $e');
      return [];
    }
  }

  static Future<bool> saveUbicacion(UbicacionModel ubicacion) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/ubicaciones'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(ubicacion.toJson())
      );
      
      return response.statusCode == 201;
    } catch (e) {
      print('Error guardando ubicación: $e');
      return false;
    }
  }

  static Future<bool> updateUbicacion(UbicacionModel ubicacion) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/v1/ubicaciones/${ubicacion.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(ubicacion.toJson())
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error actualizando ubicación: $e');
      return false;
    }
  }

  static Future<bool> deleteUbicacion(String ubicacionId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/v1/ubicaciones/$ubicacionId')
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error eliminando ubicación: $e');
      return false;
    }
  }
}