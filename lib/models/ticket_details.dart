class TicketDetails {
  final bool success;
  final String message;
  final Reservation reservation;
  final Tarrification tarrification;

  TicketDetails({
    required this.success,
    required this.message,
    required this.reservation,
    required this.tarrification,
  });

  factory TicketDetails.fromJson(Map<String, dynamic> json) {
    return TicketDetails(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      reservation: Reservation.fromJson(json['reservation']),
      tarrification: Tarrification.fromJson(json['tarrification']),
    );
  }
}

class Reservation {
  final int id;
  final String telephoneProprietaire;
  final String nomComplet;
  final int paiementsId;
  final String numeroReservation;
  final int voyagesId;
  final int utilisateursId;
  final int? idArretVoyage;
  final int compagniesId;
  final int? gareId;
  final int numeroPlace;
  final String? autreInformations;
  final int agentsId;
  final int status;
  final String createdAt;
  final String updatedAt;
  final dynamic gares;
  final Utilisateur utilisateur;
  final Paiement paiement;

  Reservation({
    required this.id,
    required this.telephoneProprietaire,
    required this.nomComplet,
    required this.paiementsId,
    required this.numeroReservation,
    required this.voyagesId,
    required this.utilisateursId,
    this.idArretVoyage,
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
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      telephoneProprietaire: json['telephone_proprietaire'] ?? '',
      nomComplet: json['nom_complet'] ?? '',
      paiementsId: json['paiements_id'],
      numeroReservation: json['numero_reservation'] ?? '',
      voyagesId: json['voyages_id'],
      utilisateursId: json['utilisateurs_id'],
      idArretVoyage: json['id_arret_voayage'],
      compagniesId: json['compagnies_id'],
      gareId: json['gare_id'],
      numeroPlace: json['numero_place'],
      autreInformations: json['autre_informations'],
      agentsId: json['agents_id'],
      status: json['status'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      gares: json['gares'],
      utilisateur: Utilisateur.fromJson(json['utilisateur'] ?? {}),
      paiement: Paiement.fromJson(json['paiement'] ?? {}),
    );
  }
}

class Utilisateur {
  final int id;
  final String? nom;
  final String? prenom;
  final String? telephone;
  final String? email;
  final String? token;

  Utilisateur({
    required this.id,
    this.nom,
    this.prenom,
    this.telephone,
    this.email,
    this.token,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'] ?? 0,
      nom: json['nom'],
      prenom: json['prenom'],
      telephone: json['telephone'],
      email: json['email'],
      token: json['token'],
    );
  }
}

class Paiement {
  final int id;
  final String nomComplet;
  final String telephoneProprietaire;
  final int utilisateurId;
  final int voyagesId;
  final int? itineraireId;
  final int? idArretVoyage;
  final int compagnieId;
  final int? garesId;
  final String numeroPlace;
  final String montant;
  final String moyenPaiement;
  final String codePaiement;
  final String referencePaiement;

  Paiement({
    required this.id,
    required this.nomComplet,
    required this.telephoneProprietaire,
    required this.utilisateurId,
    required this.voyagesId,
    this.itineraireId,
    this.idArretVoyage,
    required this.compagnieId,
    this.garesId,
    required this.numeroPlace,
    required this.montant,
    required this.moyenPaiement,
    required this.codePaiement,
    required this.referencePaiement,
  });

  factory Paiement.fromJson(Map<String, dynamic> json) {
    return Paiement(
      id: json['id'] ?? 0,
      nomComplet: json['nom_complet'] ?? '',
      telephoneProprietaire: json['telephone_proprietaire'] ?? '',
      utilisateurId: json['utilisateur_id'] ?? 0,
      voyagesId: json['voyages_id'] ?? 0,
      itineraireId: json['itineraire_id'],
      idArretVoyage: json['id_arret_voayage'],
      compagnieId: json['compagnie_id'] ?? 0,
      garesId: json['gares_id'],
      numeroPlace: json['numero_place']?.toString() ?? '',
      montant: json['montant']?.toString() ?? '0',
      moyenPaiement: json['moyenPaiement'] ?? '',
      codePaiement: json['code_paiement'] ?? '',
      referencePaiement: json['referencePaiement'] ?? '',
    );
  }
}

class Tarrification {
  final int id;
  final int compagnieId;
  final int classeId;
  final int villeDepartId;
  final int villeArriveeId;
  final int montant;
  final int estActif;
  final String createdAt;
  final String updatedAt;
  final Ville villeDepart;
  final Ville villeArrivee;
  final Compagnie compagnie;
  final Classe classe;

  Tarrification({
    required this.id,
    required this.compagnieId,
    required this.classeId,
    required this.villeDepartId,
    required this.villeArriveeId,
    required this.montant,
    required this.estActif,
    required this.createdAt,
    required this.updatedAt,
    required this.villeDepart,
    required this.villeArrivee,
    required this.compagnie,
    required this.classe,
  });

  factory Tarrification.fromJson(Map<String, dynamic> json) {
    return Tarrification(
      id: json['id'] ?? 0,
      compagnieId: json['compagnie_id'] ?? 0,
      classeId: json['classe_id'] ?? 0,
      villeDepartId: json['ville_depart_id'] ?? 0,
      villeArriveeId: json['ville_arrivee_id'] ?? 0,
      montant: json['montant'] ?? 0,
      estActif: json['est_actif'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      villeDepart: Ville.fromJson(json['ville_depart'] ?? {}),
      villeArrivee: Ville.fromJson(json['ville_arrivee'] ?? {}),
      compagnie: Compagnie.fromJson(json['compagnie'] ?? {}),
      classe: Classe.fromJson(json['classe'] ?? {}),
    );
  }
}

class Ville {
  final int id;
  final String nomVille;
  final String status;
  final String createdAt;
  final String updatedAt;

  Ville({
    required this.id,
    required this.nomVille,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Ville.fromJson(Map<String, dynamic> json) {
    return Ville(
      id: json['id'] ?? 0,
      nomVille: json['nom_ville'] ?? '',
      status: json['status']?.toString() ?? '0',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class Compagnie {
  final int id;
  final String nomCompletCompagnies;
  final String logoCompagnies;

  Compagnie({
    required this.id,
    required this.nomCompletCompagnies,
    required this.logoCompagnies,
  });

  factory Compagnie.fromJson(Map<String, dynamic> json) {
    return Compagnie(
      id: json['id'] ?? 0,
      nomCompletCompagnies: json['nom_complet_compagnies'] ?? '',
      logoCompagnies: json['logo_compagnies'] ?? '',
    );
  }
}

class Classe {
  final int id;
  final String nom;

  Classe({required this.id, required this.nom});

  factory Classe.fromJson(Map<String, dynamic> json) {
    return Classe(id: json['id'] ?? 0, nom: json['nom'] ?? '');
  }
}
