class Client {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String telephone;
  final int totalReservations;

  Client({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.telephone,
    required this.totalReservations,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['utilisateurs_id'] ?? 0,
      nom: json['utilisateur']['nom'] ?? '',
      prenom: json['utilisateur']['prenom'] ?? '',
      email: json['utilisateur']['email'] ?? '',
      telephone: json['utilisateur']['telephone'] ?? '',
      totalReservations: json['total_reservations'] ?? 0,
    );
  }

  String get fullName => '$prenom $nom';
}
