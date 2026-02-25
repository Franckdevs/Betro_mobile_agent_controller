import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:betro_agent_controller/models/ticket_details.dart';

class TicketDetailsScreen extends StatelessWidget {
  final TicketDetails ticketDetails;

  const TicketDetailsScreen({Key? key, required this.ticketDetails})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final reservation = ticketDetails.reservation;
    final tarrification = ticketDetails.tarrification;
    final utilisateur = reservation.utilisateur;
    final paiement = reservation.paiement;

    // Vérifier si les champs de réservation sont vides et utiliser les informations utilisateur si nécessaire
    final nomComplet = reservation.nomComplet.isNotEmpty
        ? reservation.nomComplet
        : '${utilisateur.nom?.trim() ?? ''} ${utilisateur.prenom?.trim() ?? ''}'
              .trim();

    final telephone = reservation.telephoneProprietaire.isNotEmpty
        ? reservation.telephoneProprietaire
        : utilisateur.telephone?.isNotEmpty == true
        ? utilisateur.telephone!
        : 'Non renseigné';

    final email = utilisateur.email?.isNotEmpty == true
        ? utilisateur.email!
        : 'Non renseigné';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Le ticket a été validé avec succès.'),
        backgroundColor: Colors.green,
        centerTitle: true,
        toolbarHeight: 80,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte unique avec toutes les informations
            _buildInfoCard(
              padding: const EdgeInsets.all(12.0),
              children: [
                // Première ligne : Informations principales
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Colonne de gauche : Informations du passager
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCompactInfoRow(
                            'N° Ticket',
                            reservation.numeroReservation,
                          ),
                          const SizedBox(height: 8),
                          _buildCompactInfoRow(
                            'Passager',
                            nomComplet.isNotEmpty
                                ? nomComplet
                                : 'Non renseigné',
                          ),
                          const SizedBox(height: 8),
                          _buildCompactInfoRow('Téléphone', telephone),
                          const SizedBox(height: 8),
                          _buildCompactInfoRow('Email', email!),
                        ],
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Colonne de droite : Détails du trajet
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCompactInfoRow(
                            'Départ',
                            tarrification.villeDepart.nomVille,
                          ),
                          const SizedBox(height: 8),
                          _buildCompactInfoRow(
                            'Destination',
                            tarrification.villeArrivee.nomVille,
                          ),
                          const SizedBox(height: 8),
                          _buildCompactInfoRow(
                            'Compagnie',
                            tarrification.compagnie.nomCompletCompagnies,
                          ),
                          const SizedBox(height: 8),
                          _buildCompactInfoRow(
                            'Classe',
                            tarrification.classe.nom,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Divider(
                    color: Colors.black12,
                    height: 1,
                    thickness: 1,
                  ),
                ),

                // Deuxième ligne : Paiement et statut
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Colonne de gauche : Paiement
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCompactInfoRow(
                            'Moyen de paiement',
                            paiement.moyenPaiement.isNotEmpty
                                ? paiement.moyenPaiement
                                : 'Non spécifié',
                          ),
                          const SizedBox(height: 8),
                          _buildCompactCopyableRow(
                            'Réf. paiement',
                            _getPaymentCode(paiement),
                            context,
                          ),
                          const SizedBox(height: 8),
                          _buildCompactInfoRow(
                            'Montant',
                            '${tarrification.montant} FCFA',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Colonne de droite : Statut
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            reservation.status,
                          ).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _getStatusIcon(reservation.status),
                              color: _getStatusColor(reservation.status),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Statut: ${_getStatusText(reservation.status)}',
                              style: TextStyle(
                                color: _getStatusColor(reservation.status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getPaymentCode(Paiement paiement) {
    if (paiement.codePaiement.isNotEmpty) {
      return paiement.codePaiement;
    } else if (paiement.referencePaiement.isNotEmpty) {
      return paiement.referencePaiement;
    }
    return 'N/A';
  }

  String _formatPaymentDate(Paiement paiement) {
    // Retourne une chaîne vide car la date de paiement n'est pas disponible dans le modèle
    return 'Non disponible';
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required List<Widget> children,
    EdgeInsetsGeometry? padding,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        padding: padding ?? const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }

  Widget _buildCompactInfoRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCopyableRow(
    String label,
    String value,
    BuildContext context,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.content_copy,
                  size: 14,
                  color: Colors.blue,
                ),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Copié dans le presse-papier'),
                      duration: Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Copier',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCopyableInfoRow(
    String label,
    String value,
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label :',
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.content_copy,
                    size: 16,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: value));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Code copié dans le presse-papier'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Copier',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(int status) {
    switch (status) {
      case 0:
        return 'Annulé';
      case 1:
        return 'Confirmé';
      case 2:
        return 'En attente';
      default:
        return 'Inconnu';
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0: // Annulé
        return Colors.red;
      case 1: // Confirmé
        return Colors.green;
      case 2: // En attente
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(int status) {
    switch (status) {
      case 0: // Annulé
        return Icons.cancel;
      case 1: // Confirmé
        return Icons.check_circle;
      case 2: // En attente
        return Icons.access_time;
      default:
        return Icons.help_outline;
    }
  }
}
