import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class BaseService {
  static String? _cachedBaseUrl;
  
  static Future<String> getBaseUrl() async {
    // Usar caché local para evitar llamadas repetidas
    if (_cachedBaseUrl != null) {
      return _cachedBaseUrl!;
    }
    
    _cachedBaseUrl = await ApiConfig.getBaseUrl();
    return _cachedBaseUrl!;
  }

  static Future<http.Response> get(String endpoint) async {
    final baseUrl = await getBaseUrl();
    
    try {
      return await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {'Connection': 'keep-alive'}
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      // Si falla, limpiar caché y reintentar una vez
      _cachedBaseUrl = null;
      ApiConfig.clearCache();
      
      final newBaseUrl = await getBaseUrl();
      return await http.get(
        Uri.parse('$newBaseUrl$endpoint'),
        headers: {'Connection': 'keep-alive'}
      ).timeout(const Duration(seconds: 10));
    }
  }

  static Future<http.Response> post(String endpoint, {Map<String, String>? headers, Object? body}) async {
    final baseUrl = await getBaseUrl();
    
    final finalHeaders = {
      'Connection': 'keep-alive',
      ...?headers,
    };
    
    try {
      return await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: finalHeaders,
        body: body,
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      // Reintentar con nueva URL si falla
      _cachedBaseUrl = null;
      final newBaseUrl = await getBaseUrl();
      return await http.post(
        Uri.parse('$newBaseUrl$endpoint'),
        headers: finalHeaders,
        body: body,
      ).timeout(const Duration(seconds: 10));
    }
  }

  static Future<http.Response> put(String endpoint, {Map<String, String>? headers, Object? body}) async {
    final baseUrl = await getBaseUrl();
    return await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: body,
    );
  }

  static Future<http.Response> delete(String endpoint) async {
    final baseUrl = await getBaseUrl();
    return await http.delete(Uri.parse('$baseUrl$endpoint'));
  }
}