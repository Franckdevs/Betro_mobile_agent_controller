class Compagnie {
  final int id;
  final int infoUserId;
  final int villesId;
  final String nomComplet;
  final String email;
  final String telephone;
  final String adresse;
  final String logoUrl;
  final String description;
  final String latitude;
  final String longitude;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Compagnie({
    required this.id,
    required this.infoUserId,
    required this.villesId,
    required this.nomComplet,
    required this.email,
    required this.telephone,
    required this.adresse,
    required this.logoUrl,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Compagnie.fromJson(Map<String, dynamic> json) {
    return Compagnie(
      id: json['id'] ?? 0,
      infoUserId: json['info_user_id'] ?? 0,
      villesId: json['villes_id'] ?? 0,
      nomComplet: json['nom_complet_compagnies'] ?? '',
      email: json['email_compagnies'] ?? '',
      telephone: json['telephone_compagnies'] ?? '',
      adresse: json['adresse_compagnies'] ?? '',
      logoUrl: json['logo_compagnies'] ?? '',
      description: json['description_compagnies'] ?? '',
      latitude: json['latitude']?.toString() ?? '0',
      longitude: json['longitude']?.toString() ?? '0',
      status: json['status']?.toString() ?? '0',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'info_user_id': infoUserId,
      'villes_id': villesId,
      'nom_complet_compagnies': nomComplet,
      'email_compagnies': email,
      'telephone_compagnies': telephone,
      'adresse_compagnies': adresse,
      'logo_compagnies': logoUrl,
      'description_compagnies': description,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
