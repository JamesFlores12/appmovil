import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../config/app_config.dart';

class AuthService {
  static const String baseUrl = AppConfig.baseUrl;

  static Future<UserModel?> login(String correo, String contrasena) async {
    try {
      print('Intentando login con: $correo');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'correo': correo,
          'contrasena': contrasena
        })
      ).timeout(Duration(seconds: 30));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserModel.fromJson(data['user']);
      }
      return null;
    } catch (e) {
      print('Error en login: $e');
      return null;
    }
  }

  static Future<bool> register(UserModel user) async {
    try {
      await Future.delayed(Duration(milliseconds: 500));
      return true;
    } catch (e) {
      print('Error en registro: $e');
      return false;
    }
  }

  static Future<UserModel?> getUserByEmail(String correo) async {
    try {
      await Future.delayed(Duration(milliseconds: 500));
      return null;
    } catch (e) {
      print('Error obteniendo usuario: $e');
      return null;
    }
  }

  static Future<bool> updatePassword(String userId, String currentPassword, String newPassword) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/auth/update-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'currentPassword': currentPassword,
          'newPassword': newPassword
        })
      ).timeout(Duration(seconds: 10));

      print('Update password response: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('Error actualizando contraseña: $e');
      return false;
    }
  }
}