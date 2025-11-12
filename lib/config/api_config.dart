import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static String? _cachedBaseUrl;
  static const String _cacheKey = 'api_base_url';
  static const int _port = 3005;
  
  // IPs comunes para probar
  static const List<String> _commonIPs = [
    '192.168.0.28', // IP actual conocida
    '192.168.1.1',
    '192.168.1.100',
    '192.168.1.101',
    '192.168.0.1',
    '192.168.0.100',
    '10.0.0.1',
    '172.16.0.1',
  ];

  static Future<String> getBaseUrl() async {
    // Si ya tenemos URL en caché, usarla (sin verificar para ser más rápido)
    if (_cachedBaseUrl != null) {
      return _cachedBaseUrl!;
    }

    // Intentar cargar desde SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final cachedUrl = prefs.getString(_cacheKey);
    
    if (cachedUrl != null) {
      _cachedBaseUrl = cachedUrl;
      
      // Verificar en background (no bloquear la carga)
      _verifyUrlInBackground(cachedUrl);
      
      return cachedUrl;
    }

    // Buscar IP automáticamente solo si no hay caché
    final detectedUrl = await _detectServerIP();
    if (detectedUrl != null) {
      _cachedBaseUrl = detectedUrl;
      await prefs.setString(_cacheKey, detectedUrl);
      return detectedUrl;
    }

    // Fallback a IP por defecto
    const fallbackUrl = 'http://192.168.0.28:$_port';
    _cachedBaseUrl = fallbackUrl;
    return fallbackUrl;
  }

  // Verificar URL en background sin bloquear
  static void _verifyUrlInBackground(String url) async {
    try {
      final isValid = await _testConnection(url);
      if (!isValid) {
        print('⚠️ URL cacheada no funciona, limpiando caché');
        clearCache();
      }
    } catch (e) {
      // Ignorar errores en verificación background
    }
  }

  static Future<String?> _detectServerIP() async {
    // Primero probar IPs comunes (más rápido)
    for (final ip in _commonIPs) {
      final testUrl = 'http://$ip:$_port';
      if (await _testConnection(testUrl)) {
        print('✅ Servidor encontrado en: $testUrl');
        return testUrl;
      }
    }

    // Solo si no encuentra en IPs comunes, probar rango de red (limitado)
    final deviceIP = await _getDeviceIP();
    if (deviceIP != null) {
      final networkBase = deviceIP.substring(0, deviceIP.lastIndexOf('.'));
      
      // Probar solo IPs más probables (1-20, 100-120, 200-220)
      final ranges = [1, 2, 3, 4, 5, 10, 11, 12, 100, 101, 102, 110, 111, 112, 200, 201, 202, 210, 211, 212];
      
      for (final i in ranges) {
        final testIP = '$networkBase.$i';
        final testUrl = 'http://$testIP:$_port';
        
        if (await _testConnection(testUrl)) {
          print('✅ Servidor encontrado en: $testUrl');
          return testUrl;
        }
      }
    }

    return null;
  }

  static Future<String?> _getDeviceIP() async {
    try {
      final interfaces = await NetworkInterface.list();
      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      print('Error obteniendo IP del dispositivo: $e');
    }
    return null;
  }

  static Future<bool> _testConnection(String url) async {
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(milliseconds: 800); // Más rápido
      
      final request = await client.getUrl(Uri.parse('$url/debug/collections'));
      final response = await request.close();
      
      client.close();
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static void clearCache() {
    _cachedBaseUrl = null;
    SharedPreferences.getInstance().then((prefs) {
      prefs.remove(_cacheKey);
    });
  }

  static Future<void> setManualUrl(String url) async {
    _cachedBaseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, url);
  }
}