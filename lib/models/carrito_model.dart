import 'product_model.dart';

class CarritoModel {
  final String? id;
  final String userId;
  final List<CarritoItem> items;
  final DateTime? updatedAt;

  CarritoModel({
    this.id,
    required this.userId,
    required this.items,
    this.updatedAt,
  });

  double get total => items.fold(0.0, (sum, item) => sum + item.subtotal);
  int get totalItems => items.fold(0, (sum, item) => sum + item.cantidad);

  factory CarritoModel.fromJson(Map<String, dynamic> json) {
    return CarritoModel(
      id: json['_id']?.toString(),
      userId: json['user_id'] ?? '',
      items: (json['items'] as List?)?.map((item) => CarritoItem.fromJson(item)).toList() ?? [],
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'items': items.map((item) => item.toJson()).toList(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}

class CarritoItem {
  final String productoId;
  final ProductModel producto;
  final int cantidad;
  final double precio;

  CarritoItem({
    required this.productoId,
    required this.producto,
    required this.cantidad,
    required this.precio,
  });

  double get subtotal => precio * cantidad;

  factory CarritoItem.fromJson(Map<String, dynamic> json) {
    return CarritoItem(
      productoId: json['producto_id'] ?? '',
      producto: ProductModel.fromJson(json['producto'] ?? {}),
      cantidad: json['cantidad'] ?? 0,
      precio: (json['precio'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'producto_id': productoId,
      'producto': producto.toJson(),
      'cantidad': cantidad,
      'precio': precio,
    };
  }
}