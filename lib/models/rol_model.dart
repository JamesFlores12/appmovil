class RolModel {
  final String? id;
  final String rol;
  final String? descripcion;

  RolModel({
    this.id,
    required this.rol,
    this.descripcion,
  });

  factory RolModel.fromJson(Map<String, dynamic> json) {
    return RolModel(
      id: json['_id']?.toString(),
      rol: json['rol'] ?? '',
      descripcion: json['descripcion'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rol': rol,
      if (descripcion != null) 'descripcion': descripcion,
    };
  }
}