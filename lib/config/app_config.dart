class AppConfig {
  static const String serverIP = '192.168.0.28';
  static const int serverPort = 3005;
  static const String baseUrl = 'http://$serverIP:$serverPort';
  
  // Endpoint para obtener configuración dinámica del servidor
  static const String configEndpoint = '$baseUrl/api/config';
}