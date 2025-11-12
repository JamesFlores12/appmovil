class PedidoModel {
  final String? id;
  final String clienteId;
  final String? conductorId;
  final String estado;
  final List<PedidoItem> items;
  final String? observaciones;
  final UbicacionEntrega? ubicacionEntrega;
  final String? ubicacionId;
  final String? facturaId;
  final double montoUnitario;
  final double totalImporte;
  final int totalItems;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DatosUbicacion? datosUbicacion;
  final DatosFactura? datosFactura;
  final UbicacionConductor? ubicacionConductor;
  final double total;

  PedidoModel({
    this.id,
    required this.clienteId,
    this.conductorId,
    this.estado = 'PENDIENTE',
    required this.items,
    this.observaciones,
    this.ubicacionEntrega,
    this.ubicacionId,
    this.facturaId,
    required this.montoUnitario,
    required this.totalImporte,
    required this.totalItems,
    this.createdAt,
    this.updatedAt,
    this.datosUbicacion,
    this.datosFactura,
    this.ubicacionConductor,
    required this.total,
  });

  factory PedidoModel.fromJson(Map<String, dynamic> json) {
    return PedidoModel(
      id: json['_id']?.toString(),
      clienteId: json['cliente_id'] ?? '',
      conductorId: json['conductor_id'],
      estado: json['estado'] ?? 'pendiente',
      items: (json['items'] as List?)?.map((item) => PedidoItem.fromJson(item)).toList() ?? [],
      observaciones: json['observaciones'],
      ubicacionEntrega: json['ubicacion_entrega'] != null ? UbicacionEntrega.fromJson(json['ubicacion_entrega']) : null,
      ubicacionId: json['ubicacion_id']?.toString(),
      facturaId: json['factura_id']?.toString(),
      montoUnitario: (json['monto_unitario'] as num?)?.toDouble() ?? 0.0,
      totalImporte: (json['total_importe'] as num?)?.toDouble() ?? 0.0,
      totalItems: json['total_items'] ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      datosUbicacion: json['datos_ubicacion'] != null ? DatosUbicacion.fromJson(json['datos_ubicacion']) : null,
      datosFactura: json['datos_factura'] != null ? DatosFactura.fromJson(json['datos_factura']) : null,
      ubicacionConductor: json['ubicacion_conductor'] != null ? UbicacionConductor.fromJson(json['ubicacion_conductor']) : null,
      total: (json['total'] as num?)?.toDouble() ?? (json['total_importe'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cliente_id': clienteId,
      if (conductorId != null) 'conductor_id': conductorId,
      'estado': estado,
      'items': items.map((item) => item.toJson()).toList(),
      if (observaciones != null) 'observaciones': observaciones,
      if (ubicacionEntrega != null) 'ubicacion_entrega': ubicacionEntrega!.toJson(),
      if (ubicacionId != null) 'ubicacion_id': ubicacionId,
      if (facturaId != null) 'factura_id': facturaId,
      'monto_unitario': montoUnitario,
      'total_importe': totalImporte,
      'total_items': totalItems,
      'total': total,
    };
  }
}

class PedidoItem {
  final String productoId;
  final int cantidad;
  final double precioUnit;
  final ProductoInfo producto;
  final double precio;

  PedidoItem({
    required this.productoId,
    required this.cantidad,
    required this.precioUnit,
    required this.producto,
    required this.precio,
  });

  factory PedidoItem.fromJson(Map<String, dynamic> json) {
    return PedidoItem(
      productoId: json['producto_id'] ?? '',
      cantidad: json['cantidad'] ?? 0,
      precioUnit: (json['precio_unit'] as num?)?.toDouble() ?? 0.0,
      producto: json['producto'] != null ? ProductoInfo.fromJson(json['producto']) : ProductoInfo(nombre: 'Producto', descripcion: null, imagenUrl: null),
      precio: (json['precio'] as num?)?.toDouble() ?? (json['precio_unit'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'producto_id': productoId,
      'cantidad': cantidad,
      'precio_unit': precioUnit,
      'precio': precio,
      'producto': {
        'nombre': producto.nombre,
        'descripcion': producto.descripcion,
        'imagen_url': producto.imagenUrl,
      },
    };
  }
}

class ProductoInfo {
  final String nombre;
  final String? descripcion;
  final String? imagenUrl;

  ProductoInfo({
    required this.nombre,
    this.descripcion,
    this.imagenUrl,
  });

  factory ProductoInfo.fromJson(Map<String, dynamic> json) {
    return ProductoInfo(
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'],
      imagenUrl: json['imagen_url'],
    );
  }
}

class DatosUbicacion {
  final String nombre;
  final String direccion;
  final String? referencia;
  final double latitud;
  final double longitud;

  DatosUbicacion({
    required this.nombre,
    required this.direccion,
    this.referencia,
    required this.latitud,
    required this.longitud,
  });

  factory DatosUbicacion.fromJson(Map<String, dynamic> json) {
    return DatosUbicacion(
      nombre: json['nombre'] ?? '',
      direccion: json['direccion'] ?? '',
      referencia: json['referencia'],
      latitud: (json['latitud'] as num?)?.toDouble() ?? 0.0,
      longitud: (json['longitud'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class DatosFactura {
  final String razonSocial;
  final String nit;
  final String? telefono;
  final String? email;

  DatosFactura({
    required this.razonSocial,
    required this.nit,
    this.telefono,
    this.email,
  });

  factory DatosFactura.fromJson(Map<String, dynamic> json) {
    return DatosFactura(
      razonSocial: json['razon_social'] ?? '',
      nit: json['nit'] ?? '',
      telefono: json['telefono'],
      email: json['email'],
    );
  }
}

class UbicacionEntrega {
  final String direccion;
  final String? referencia;
  final GeoPoint? geo;

  UbicacionEntrega({
    required this.direccion,
    this.referencia,
    this.geo,
  });

  factory UbicacionEntrega.fromJson(Map<String, dynamic> json) {
    return UbicacionEntrega(
      direccion: json['direccion'] ?? '',
      referencia: json['referencia'],
      geo: json['geo'] != null ? GeoPoint.fromJson(json['geo']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'direccion': direccion,
      if (referencia != null) 'referencia': referencia,
      if (geo != null) 'geo': geo!.toJson(),
    };
  }
}

class GeoPoint {
  final String type;
  final List<double> coordinates;

  GeoPoint({
    this.type = 'Point',
    required this.coordinates,
  });

  factory GeoPoint.fromJson(Map<String, dynamic> json) {
    return GeoPoint(
      type: json['type'] ?? 'Point',
      coordinates: List<double>.from(json['coordinates'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'coordinates': coordinates,
    };
  }
}

class UbicacionConductor {
  final double latitud;
  final double longitud;
  final DateTime? timestamp;

  UbicacionConductor({
    required this.latitud,
    required this.longitud,
    this.timestamp,
  });

  factory UbicacionConductor.fromJson(Map<String, dynamic> json) {
    return UbicacionConductor(
      latitud: (json['latitud'] as num?)?.toDouble() ?? 0.0,
      longitud: (json['longitud'] as num?)?.toDouble() ?? 0.0,
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitud': latitud,
      'longitud': longitud,
      if (timestamp != null) 'timestamp': timestamp!.toIso8601String(),
    };
  }
}