import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/categoria_model.dart';
import '../config/app_config.dart';

class CategoriaService {
  static const String baseUrl = AppConfig.baseUrl;

  static Future<List<CategoriaModel>> getAllCategorias() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/v1/categorias'));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((categoria) => CategoriaModel.fromJson(categoria)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo categorías: $e');
      return [];
    }
  }
}