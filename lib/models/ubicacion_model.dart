class UbicacionModel {
  final String? id;
  final String userId;
  final String nombre;
  final String direccion;
  final String? referencia;
  final double latitud;
  final double longitud;
  final bool esPrincipal;
  final DateTime? createdAt;

  UbicacionModel({
    this.id,
    required this.userId,
    required this.nombre,
    required this.direccion,
    this.referencia,
    required this.latitud,
    required this.longitud,
    this.esPrincipal = false,
    this.createdAt,
  });

  factory UbicacionModel.fromJson(Map<String, dynamic> json) {
    return UbicacionModel(
      id: json['_id']?.toString(),
      userId: json['user_id'] ?? '',
      nombre: json['nombre'] ?? '',
      direccion: json['direccion'] ?? '',
      referencia: json['referencia'],
      latitud: (json['latitud'] as num?)?.toDouble() ?? 0.0,
      longitud: (json['longitud'] as num?)?.toDouble() ?? 0.0,
      esPrincipal: json['es_principal'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'nombre': nombre,
      'direccion': direccion,
      if (referencia != null) 'referencia': referencia,
      'latitud': latitud,
      'longitud': longitud,
      'es_principal': esPrincipal,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}