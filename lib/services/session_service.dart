import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';

class SessionService {
  static const String _userKey = 'current_user';
  static const String _tokenKey = 'auth_token';
  static const String _tempUserKey = 'temp_user';
  
  static UserModel? _tempUser;
  
  static Future<void> saveUser(UserModel user, {bool persistent = true}) async {
    if (persistent) {
      final prefs = await SharedPreferences.getInstance();
      final userJson = jsonEncode(user.toJson());
      await prefs.setString(_userKey, userJson);
    } else {
      _tempUser = user;
    }
  }
  
  static Future<UserModel?> getCurrentUser() async {
    try {
      // Primero verificar si hay un usuario temporal
      if (_tempUser != null) {
        return _tempUser;
      }
      
      // Luego verificar en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      
      if (userJson != null) {
        final userMap = jsonDecode(userJson);
        return UserModel.fromJson(userMap);
      }
      return null;
    } catch (e) {
      print('Error obteniendo usuario actual: $e');
      return null;
    }
  }
  
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);
    _tempUser = null;
  }
  
  static Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }
  
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }
  
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }
}