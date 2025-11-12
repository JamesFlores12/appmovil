import '../config/api_config.dart';

class NetworkHelper {
  // Configurar IP manualmente si la detección automática falla
  static Future<void> setManualIP(String ip) async {
    final url = 'http://$ip:3005';
    await ApiConfig.setManualUrl(url);
    print('✅ IP configurada manualmente: $url');
  }
  
  // Probar conexión con IP específica
  static Future<bool> testIP(String ip) async {
    final url = 'http://$ip:3005';
    return await ApiConfig._testConnection(url);
  }
  
  // Obtener IP actual configurada
  static Future<String> getCurrentIP() async {
    final url = await ApiConfig.getBaseUrl();
    return url.replaceAll('http://', '').replaceAll(':3005', '');
  }
  
  // Limpiar configuración y forzar nueva detección
  static void resetNetworkConfig() {
    ApiConfig.clearCache();
    print('🔄 Configuración de red reiniciada');
  }
}