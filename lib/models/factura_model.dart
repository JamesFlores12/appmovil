class FacturaModel {
  final String? id;
  final String userId;
  final String razonSocial;
  final String nit;
  final String? telefono;
  final String? email;
  final bool esPrincipal;
  final DateTime? createdAt;

  FacturaModel({
    this.id,
    required this.userId,
    required this.razonSocial,
    required this.nit,
    this.telefono,
    this.email,
    this.esPrincipal = false,
    this.createdAt,
  });

  factory FacturaModel.fromJson(Map<String, dynamic> json) {
    return FacturaModel(
      id: json['_id']?.toString(),
      userId: json['user_id'] ?? '',
      razonSocial: json['razon_social'] ?? '',
      nit: json['nit'] ?? '',
      telefono: json['telefono'],
      email: json['email'],
      esPrincipal: json['es_principal'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'razon_social': razonSocial,
      'nit': nit,
      if (telefono != null) 'telefono': telefono,
      if (email != null) 'email': email,
      'es_principal': esPrincipal,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}