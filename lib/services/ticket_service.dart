import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ticket_model.dart';
import '../models/pedido_model.dart';
import '../models/ubicacion_model.dart';
import '../models/factura_model.dart';
import '../models/user_model.dart';
import '../models/carrito_model.dart';
import '../config/app_config.dart';

class TicketService {
  static const String baseUrl = AppConfig.baseUrl;

  static Future<TicketModel?> generateTicket(
    PedidoModel pedido,
    UserModel cliente,
    UbicacionModel ubicacion,
    FacturaModel factura,
    List<CarritoItem> items,
  ) async {
    try {
      final numeroTicket = _generateTicketNumber();
      
      final ticket = TicketModel(
        pedidoId: pedido.id!,
        numeroTicket: numeroTicket,
        clienteId: cliente.id!,
        cliente: DatosCliente(
          nombre: cliente.nombre,
          apellido: cliente.apellido,
          correo: cliente.correo,
          telefono: cliente.telefono,
        ),
        facturacion: DatosFacturacion(
          razonSocial: factura.razonSocial,
          nit: factura.nit,
          telefono: factura.telefono,
          email: factura.email,
        ),
        entrega: DatosEntrega(
          direccion: ubicacion.direccion,
          referencia: ubicacion.referencia,
          nombre: ubicacion.nombre,
          latitud: ubicacion.latitud,
          longitud: ubicacion.longitud,
        ),
        items: items.map((item) => ItemTicket(
          productoId: item.productoId,
          nombre: item.producto.nombre,
          presentacion: item.producto.presentacion,
          cantidad: item.cantidad,
          precioUnitario: item.precio,
          subtotal: item.subtotal,
        )).toList(),
        resumen: ResumenPago(
          subtotal: pedido.totalImporte,
          total: pedido.totalImporte,
          totalItems: pedido.totalItems,
        ),
        fechaEmision: DateTime.now(),
      );

      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/tickets'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(ticket.toJson())
      );
      
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return TicketModel.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error generando ticket: $e');
      return null;
    }
  }

  static Future<List<TicketModel>> getUserTickets(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/tickets/user/$userId')
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((ticket) => TicketModel.fromJson(ticket)).toList();
      }
      return [];
    } catch (e) {
      print('Error obteniendo tickets: $e');
      return [];
    }
  }

  static Future<TicketModel?> getTicketById(String ticketId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/tickets/$ticketId')
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return TicketModel.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error obteniendo ticket: $e');
      return null;
    }
  }

  static String _generateTicketNumber() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch.toString().substring(7);
    return 'TKT-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$timestamp';
  }
}