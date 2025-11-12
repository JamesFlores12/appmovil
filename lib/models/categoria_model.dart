class CategoriaModel {
  final String? id;
  final String nombre;
  final bool estado;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CategoriaModel({
    this.id,
    required this.nombre,
    this.estado = true,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoriaModel.fromJson(Map<String, dynamic> json) {
    return CategoriaModel(
      id: json['_id']?.toString(),
      nombre: json['nombre'] ?? '',
      estado: json['estado'] ?? true,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'estado': estado,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}