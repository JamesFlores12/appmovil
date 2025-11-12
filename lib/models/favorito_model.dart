class FavoritoModel {
  final String? id;
  final String usuarioId;
  final List<String> productos;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FavoritoModel({
    this.id,
    required this.usuarioId,
    required this.productos,
    this.createdAt,
    this.updatedAt,
  });

  factory FavoritoModel.fromJson(Map<String, dynamic> json) {
    return FavoritoModel(
      id: json['_id']?.toString(),
      usuarioId: json['usuario_id'] ?? '',
      productos: List<String>.from(json['productos'] ?? []),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usuario_id': usuarioId,
      'productos': productos,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}