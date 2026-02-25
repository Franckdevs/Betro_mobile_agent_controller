class Reservation {
  final int id;
  final String? telephoneProprietaire;
  final String? nomComplet;
  final int paiementsId;
  final String numeroReservation;
  final int voyagesId;
  final int utilisateursId;
  final int idArretVoyage;
  final int compagniesId;
  final int? gareId;
  final int numeroPlace;
  final String? autreInformations;
  final int agentsId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final dynamic gares;
  final Map<String, dynamic> utilisateur;
  final Map<String, dynamic> paiement;
  final Map<String, dynamic> arret;

  Reservation({
    required this.id,
    this.telephoneProprietaire,
    this.nomComplet,
    required this.paiementsId,
    required this.numeroReservation,
    required this.voyagesId,
    required this.utilisateursId,
    required this.idArretVoyage,
    required this.compagniesId,
    this.gareId,
    required this.numeroPlace,
    this.autreInformations,
    required this.agentsId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.gares,
    required this.utilisateur,
    required this.paiement,
    required this.arret,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      telephoneProprietaire: json['telephone_proprietaire'],
      nomComplet: json['nom_complet'],
      paiementsId: json['paiements_id'],
      numeroReservation: json['numero_reservation'],
      voyagesId: json['voyages_id'],
      utilisateursId: json['utilisateurs_id'],
      idArretVoyage: json['id_arret_voayage'],
      compagniesId: json['compagnies_id'],
      gareId: json['gare_id'],
      numeroPlace: json['numero_place'],
      autreInformations: json['autre_informations'],
      agentsId: json['agents_id'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      gares: json['gares'],
      utilisateur: Map<String, dynamic>.from(json['utilisateur']),
      paiement: Map<String, dynamic>.from(json['paiement']),
      arret: Map<String, dynamic>.from(json['arret']),
    );
  }
}
