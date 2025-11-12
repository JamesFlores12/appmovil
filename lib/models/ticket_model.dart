import 'pedido_model.dart';
import 'ubicacion_model.dart';
import 'factura_model.dart';
import 'product_model.dart';

class TicketModel {
  final String? id;
  final String pedidoId;
  final String numeroTicket;
  final String clienteId;
  final DatosCliente cliente;
  final DatosFacturacion facturacion;
  final DatosEntrega entrega;
  final List<ItemTicket> items;
  final ResumenPago resumen;
  final String estado;
  final DateTime fechaEmision;
  final DateTime? fechaEntrega;

  TicketModel({
    this.id,
    required this.pedidoId,
    required this.numeroTicket,
    required this.clienteId,
    required this.cliente,
    required this.facturacion,
    required this.entrega,
    required this.items,
    required this.resumen,
    this.estado = 'EMITIDO',
    required this.fechaEmision,
    this.fechaEntrega,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['_id']?.toString(),
      pedidoId: json['pedido_id'] ?? '',
      numeroTicket: json['numero_ticket'] ?? '',
      clienteId: json['cliente_id'] ?? '',
      cliente: DatosCliente.fromJson(json['cliente'] ?? {}),
      facturacion: DatosFacturacion.fromJson(json['facturacion'] ?? {}),
      entrega: DatosEntrega.fromJson(json['entrega'] ?? {}),
      items: (json['items'] as List?)?.map((item) => ItemTicket.fromJson(item)).toList() ?? [],
      resumen: ResumenPago.fromJson(json['resumen'] ?? {}),
      estado: json['estado'] ?? 'EMITIDO',
      fechaEmision: json['fecha_emision'] != null ? DateTime.parse(json['fecha_emision']) : DateTime.now(),
      fechaEntrega: json['fecha_entrega'] != null ? DateTime.parse(json['fecha_entrega']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pedido_id': pedidoId,
      'numero_ticket': numeroTicket,
      'cliente_id': clienteId,
      'cliente': cliente.toJson(),
      'facturacion': facturacion.toJson(),
      'entrega': entrega.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'resumen': resumen.toJson(),
      'estado': estado,
      'fecha_emision': fechaEmision.toIso8601String(),
      if (fechaEntrega != null) 'fecha_entrega': fechaEntrega!.toIso8601String(),
    };
  }
}

class DatosCliente {
  final String nombre;
  final String apellido;
  final String correo;
  final String? telefono;

  DatosCliente({
    required this.nombre,
    required this.apellido,
    required this.correo,
    this.telefono,
  });

  factory DatosCliente.fromJson(Map<String, dynamic> json) {
    return DatosCliente(
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      correo: json['correo'] ?? '',
      telefono: json['telefono'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'correo': correo,
      if (telefono != null) 'telefono': telefono,
    };
  }
}

class DatosFacturacion {
  final String razonSocial;
  final String nit;
  final String? telefono;
  final String? email;

  DatosFacturacion({
    required this.razonSocial,
    required this.nit,
    this.telefono,
    this.email,
  });

  factory DatosFacturacion.fromJson(Map<String, dynamic> json) {
    return DatosFacturacion(
      razonSocial: json['razon_social'] ?? '',
      nit: json['nit'] ?? '',
      telefono: json['telefono'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'razon_social': razonSocial,
      'nit': nit,
      if (telefono != null) 'telefono': telefono,
      if (email != null) 'email': email,
    };
  }
}

class DatosEntrega {
  final String direccion;
  final String? referencia;
  final String nombre;
  final double latitud;
  final double longitud;

  DatosEntrega({
    required this.direccion,
    this.referencia,
    required this.nombre,
    required this.latitud,
    required this.longitud,
  });

  factory DatosEntrega.fromJson(Map<String, dynamic> json) {
    return DatosEntrega(
      direccion: json['direccion'] ?? '',
      referencia: json['referencia'],
      nombre: json['nombre'] ?? '',
      latitud: (json['latitud'] as num?)?.toDouble() ?? 0.0,
      longitud: (json['longitud'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'direccion': direccion,
      if (referencia != null) 'referencia': referencia,
      'nombre': nombre,
      'latitud': latitud,
      'longitud': longitud,
    };
  }
}

class ItemTicket {
  final String productoId;
  final String nombre;
  final String presentacion;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  ItemTicket({
    required this.productoId,
    required this.nombre,
    required this.presentacion,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  factory ItemTicket.fromJson(Map<String, dynamic> json) {
    return ItemTicket(
      productoId: json['producto_id'] ?? '',
      nombre: json['nombre'] ?? '',
      presentacion: json['presentacion'] ?? '',
      cantidad: json['cantidad'] ?? 0,
      precioUnitario: (json['precio_unitario'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'producto_id': productoId,
      'nombre': nombre,
      'presentacion': presentacion,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'subtotal': subtotal,
    };
  }
}

class ResumenPago {
  final double subtotal;
  final double descuento;
  final double impuestos;
  final double costoEnvio;
  final double total;
  final int totalItems;

  ResumenPago({
    required this.subtotal,
    this.descuento = 0.0,
    this.impuestos = 0.0,
    this.costoEnvio = 0.0,
    required this.total,
    required this.totalItems,
  });

  factory ResumenPago.fromJson(Map<String, dynamic> json) {
    return ResumenPago(
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      descuento: (json['descuento'] as num?)?.toDouble() ?? 0.0,
      impuestos: (json['impuestos'] as num?)?.toDouble() ?? 0.0,
      costoEnvio: (json['costo_envio'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      totalItems: json['total_items'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subtotal': subtotal,
      'descuento': descuento,
      'impuestos': impuestos,
      'costo_envio': costoEnvio,
      'total': total,
      'total_items': totalItems,
    };
  }
}