class UserModel {
  final String? id;
  final String nombre;
  final String apellido;
  final String correo;
  final String? contrasena;
  final String? telefono;
  final String? rolId;
  final String? rol;
  final String? codigoAcceso;
  final bool estado;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.correo,
    this.contrasena,
    this.telefono,
    this.rolId,
    this.rol,
    this.codigoAcceso,
    this.estado = true,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id']?.toString(),
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      correo: json['correo'] ?? '',
      contrasena: json['contrasena'],
      telefono: json['telefono'],
      rolId: json['rol_id']?.toString(),
      rol: json['rol'],
      codigoAcceso: json['codigo_acceso'],
      estado: json['estado'] ?? true,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'correo': correo,
      if (contrasena != null) 'contrasena': contrasena,
      if (telefono != null) 'telefono': telefono,
      if (rolId != null) 'rol_id': rolId,
      if (rol != null) 'rol': rol,
      if (codigoAcceso != null) 'codigo_acceso': codigoAcceso,
      'estado': estado,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }
}