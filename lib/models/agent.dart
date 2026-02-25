import 'package:betro_agent_controller/models/compagnie.dart';

class Agent {
  final int id;
  final int? compagnieId;
  final int? gareId;
  final String nom;
  final String prenom;
  final String email;
  final String token;
  final String status;
  final String ec;
  final Compagnie? compagnie;
  final DateTime createdAt;
  final DateTime updatedAt;

  Agent({
    required this.id,
    this.compagnieId,
    this.gareId,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.token,
    required this.status,
    required this.ec,
    this.compagnie,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(
      id: json['id'],
      compagnieId: json['compagnie_id'],
      gareId: json['gare_id'],
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      token: json['token'] ?? '',
      status: json['status'] ?? '',
      ec: json['ec'] ?? '',
      compagnie: json['compagnie'] != null
          ? Compagnie.fromJson(json['compagnie'])
          : null,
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
      'compagnie_id': compagnieId,
      'gare_id': gareId,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'token': token,
      'status': status,
      'ec': ec,
      'compagnie': compagnie?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
