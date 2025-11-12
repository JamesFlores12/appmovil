import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pedido_model.dart';
import '../config/app_config.dart';

class ConductorService {
  static const String baseUrl = AppConfig.baseUrl;

  static Future<List<PedidoModel>> getPedidosPendientes() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/conductor/pedidos-pendientes')
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((pedido) => PedidoModel.fromJson(pedido)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo pedidos pendientes: $e');
      return [];
    }
  }

  static Future<List<PedidoModel>> getPedidosPendientesConductor(String conductorId) async {
    try {
      print('Buscando pedidos para conductor ID: $conductorId');
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/conductor/pedidos/$conductorId?estado=en_proceso')
      );
      
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('Pedidos encontrados: ${data.length}');
        return data.map((pedido) => PedidoModel.fromJson(pedido)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo pedidos pendientes del conductor: $e');
      return [];
    }
  }

  static Future<List<PedidoModel>> getPedidosCompletados() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/conductor/pedidos-pendientes?estado=entregado')
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((pedido) => PedidoModel.fromJson(pedido)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo pedidos completados: $e');
      return [];
    }
  }

  static Future<List<PedidoModel>> getPedidosConductor(String conductorId, {String? estado}) async {
    try {
      String url = '$baseUrl/api/v1/conductor/pedidos/$conductorId';
      if (estado != null) {
        url += '?estado=$estado';
      }
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((pedido) => PedidoModel.fromJson(pedido)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo pedidos del conductor: $e');
      return [];
    }
  }

  static Future<bool> asignarPedido(String pedidoId, String conductorId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/v1/pedidos/$pedidoId/asignar-conductor'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'conductorId': conductorId})
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error asignando pedido: $e');
      return false;
    }
  }

  static Future<bool> cambiarEstadoPedido(String pedidoId, String estado, {Map<String, dynamic>? ubicacionConductor}) async {
    try {
      final body = {
        'estado': estado,
        if (ubicacionConductor != null) 'ubicacion_conductor': ubicacionConductor,
      };

      final response = await http.put(
        Uri.parse('$baseUrl/api/v1/pedidos/$pedidoId/cambiar-estado'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body)
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error cambiando estado del pedido: $e');
      return false;
    }
  }

  static Future<bool> actualizarUbicacionTiempoReal(String pedidoId, double latitud, double longitud) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/v1/pedidos/$pedidoId/ubicacion-tiempo-real'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'latitud': latitud,
          'longitud': longitud,
        })
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error actualizando ubicación en tiempo real: $e');
      return false;
    }
  }

  static Future<bool> confirmarPedido(String pedidoId) async {
    return cambiarEstadoPedido(pedidoId, 'confirmado');
  }

  static Future<bool> marcarEnCamino(String pedidoId) async {
    return cambiarEstadoPedido(pedidoId, 'en_camino');
  }

  static Future<bool> validarTicketQR(String qrData, String conductorId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/tickets/validar-qr'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'qrData': qrData,
          'conductorId': conductorId,
        })
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error validando ticket QR: $e');
      return false;
    }
  }

  static Future<bool> validarTicketQRConPedido(String qrData, String conductorId, String pedidoEsperado) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/tickets/validar-qr'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'qrData': qrData,
          'conductorId': conductorId,
          'pedidoEsperado': pedidoEsperado,
        })
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error validando ticket QR con pedido: $e');
      return false;
    }
  }

  static Future<bool> detenerCompartirUbicacion(String pedidoId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/v1/pedidos/$pedidoId/ubicacion-tiempo-real')
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error deteniendo compartir ubicación: $e');
      return false;
    }
  }
}