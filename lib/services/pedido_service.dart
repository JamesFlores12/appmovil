import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pedido_model.dart';
import '../models/carrito_model.dart';
import '../models/ubicacion_model.dart';
import '../models/factura_model.dart';
import '../models/user_model.dart';
import 'ticket_service.dart';
import 'base_service.dart';

class PedidoService {

  static Future<List<PedidoModel>> getUserPedidos(String userId) async {
    try {
      final response = await BaseService.get('/api/v1/pedidos/$userId');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((pedido) => PedidoModel.fromJson(pedido)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo pedidos: $e');
      return [];
    }
  }
  
  static Future<bool> createPedido(PedidoModel pedido) async {
    try {
      final response = await BaseService.post(
        '/api/v1/pedidos',
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(pedido.toJson())
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error creando pedido: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> createPedidoFromCarrito(
    UserModel cliente,
    CarritoModel carrito,
    UbicacionModel ubicacion,
    FacturaModel factura,
    {String? observaciones}
  ) async {
    try {
      final items = carrito.items.map((item) => PedidoItem(
        productoId: item.productoId,
        cantidad: item.cantidad,
        precioUnit: item.precio,
        producto: ProductoInfo(
          nombre: item.producto.nombre,
          descripcion: item.producto.descripcion,
          imagenUrl: item.producto.imagenUrl,
        ),
        precio: item.precio,
      )).toList();

      final ubicacionEntrega = UbicacionEntrega(
        direccion: ubicacion.direccion,
        referencia: ubicacion.referencia,
        geo: GeoPoint(coordinates: [ubicacion.longitud, ubicacion.latitud]),
      );

      // Calcular valores correctos
      final totalItems = carrito.items.fold<int>(0, (sum, item) => sum + item.cantidad);
      final totalImporte = carrito.items.fold<double>(0, (sum, item) => sum + (item.precio * item.cantidad));
      final montoPromedio = totalItems > 0 ? totalImporte / totalItems : 0.0;

      final pedido = PedidoModel(
        clienteId: cliente.id!,
        items: items,
        observaciones: observaciones,
        ubicacionEntrega: ubicacionEntrega,
        ubicacionId: ubicacion.id,
        facturaId: factura.id,
        montoUnitario: montoPromedio,
        totalImporte: totalImporte,
        totalItems: totalItems,
        total: totalImporte,
      );

      final response = await BaseService.post(
        '/api/v1/pedidos',
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(pedido.toJson())
      );
      
      if (response.statusCode == 201) {
        final pedidoData = jsonDecode(response.body);
        final pedidoCreado = PedidoModel.fromJson(pedidoData);
        
        // Generar ticket automáticamente
        final ticket = await TicketService.generateTicket(
          pedidoCreado,
          cliente,
          ubicacion,
          factura,
          carrito.items,
        );
        
        return {
          'pedido': pedidoCreado,
          'ticket': ticket,
        };
      }
      return null;
    } catch (e) {
      print('Error creando pedido: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getUbicacionConductor(String pedidoId) async {
    try {
      final response = await BaseService.get('/api/v1/pedidos/$pedidoId/ubicacion-conductor');
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error obteniendo ubicación del conductor: $e');
      return null;
    }
  }

  static Future<bool> cancelarPedido(String pedidoId) async {
    try {
      final response = await BaseService.put(
        '/api/v1/pedidos/$pedidoId/cancelar',
        headers: {'Content-Type': 'application/json'},
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error cancelando pedido: $e');
      return false;
    }
  }

  static Future<bool> limpiarUbicacionConductor(String pedidoId) async {
    try {
      final response = await BaseService.delete('/api/v1/pedidos/$pedidoId/ubicacion-tiempo-real');
      return response.statusCode == 200;
    } catch (e) {
      print('Error limpiando ubicación: $e');
      return false;
    }
  }
}