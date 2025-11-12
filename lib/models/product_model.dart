

class ProductModel {
  final String? id;
  final String nombre;
  final String presentacion;
  final String descripcion;
  final double precio;
  final int stock;
  final bool disponible;
  final String? imagenUrl;
  final String? categoriaId;
  final DateTime? updatedAt;

  ProductModel({
    this.id,
    required this.nombre,
    required this.presentacion,
    required this.descripcion,
    required this.precio,
    required this.stock,
    required this.disponible,
    this.imagenUrl,
    this.categoriaId,
    this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id']?.toString(),
      nombre: json['nombre'] ?? '',
      presentacion: json['presentacion'] ?? '',
      descripcion: json['descripcion'] ?? '',
      precio: (json['precio'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] ?? 0,
      disponible: json['disponible'] ?? true,
      imagenUrl: json['imagen_url'],
      categoriaId: json['categoria_id']?.toString(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'presentacion': presentacion,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
      'disponible': disponible,
      if (imagenUrl != null) 'imagen_url': imagenUrl,
      if (categoriaId != null) 'categoria_id': categoriaId,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}