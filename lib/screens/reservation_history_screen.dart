import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reservation.dart' as reservation_model;
import '../models/ticket_details.dart';
import '../services/reservation_service.dart';
import '../services/auth_service.dart';
import 'ticket_details_screen.dart';
import 'login_page.dart';

class ReservationHistoryScreen extends StatefulWidget {
  const ReservationHistoryScreen({Key? key}) : super(key: key);

  @override
  _ReservationHistoryScreenState createState() =>
      _ReservationHistoryScreenState();
}

class _ReservationHistoryScreenState extends State<ReservationHistoryScreen> {
  late Future<List<reservation_model.Reservation>> _reservationsFuture;
  List<reservation_model.Reservation> _allReservations = [];
  List<reservation_model.Reservation> _filteredReservations = [];
  int _reservationCount = 0;
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reservationsFuture = _loadReservations();
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<List<reservation_model.Reservation>> _loadReservations() async {
    try {
      final reservations = await ReservationService.getReservations();
      if (!mounted) return [];

      setState(() {
        _allReservations = reservations;
        _filteredReservations = List.from(_allReservations);
        _reservationCount = _filteredReservations.length;
      });

      return _filteredReservations;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur lors du chargement des réservations: ${e.toString()}',
            ),
          ),
        );
      }
      rethrow;
    }
  }

  void _applyDateFilter() {
    if (!mounted) return;

    setState(() {
      if (_startDate == null && _endDate == null) {
        _filteredReservations = List.from(_allReservations);
      } else {
        _filteredReservations = _allReservations.where((reservation) {
          final reservationDate = reservation.createdAt;
          // Vérifie si la date de la réservation est après la date de début (si spécifiée)
          bool matchesStartDate =
              _startDate == null ||
              reservationDate.isAfter(
                _startDate!.subtract(const Duration(days: 1)),
              );
          // Vérifie si la date de la réservation est avant la date de fin (si spécifiée)
          bool matchesEndDate =
              _endDate == null ||
              reservationDate.isBefore(_endDate!.add(const Duration(days: 1)));
          return matchesStartDate && matchesEndDate;
        }).toList();
      }
      _reservationCount = _filteredReservations.length;
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? _startDate ?? DateTime.now()
          : _endDate ?? (_startDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = DateTime(picked.year, picked.month, picked.day);
          _startDateController.text = DateFormat(
            'dd/MM/yyyy',
          ).format(_startDate!);

          // Si la date de fin est antérieure à la nouvelle date de début, on la réinitialise
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
            _endDateController.clear();
          }
        } else {
          _endDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            23,
            59,
            59,
          );
          _endDateController.text = DateFormat('dd/MM/yyyy').format(picked);
        }
      });

      // Appliquer le filtre immédiatement après la sélection de la date
      _applyDateFilter();
    }
  }

  // Fonction pour convertir une réservation en TicketDetails
  TicketDetails _convertToTicketDetails(
    reservation_model.Reservation reservation,
  ) {
    return TicketDetails(
      success: true,
      message: 'Détails de la réservation',
      reservation: Reservation(
        id: reservation.id,
        telephoneProprietaire: reservation.telephoneProprietaire ?? '',
        nomComplet: reservation.nomComplet ?? '',
        paiementsId: reservation.paiementsId,
        numeroReservation: reservation.numeroReservation,
        voyagesId: reservation.voyagesId,
        utilisateursId: reservation.utilisateursId,
        idArretVoyage: reservation.idArretVoyage,
        compagniesId: reservation.compagniesId,
        gareId: reservation.gareId,
        numeroPlace: reservation.numeroPlace,
        autreInformations: reservation.autreInformations,
        agentsId: reservation.agentsId,
        status: int.tryParse(reservation.status) ?? 0,
        createdAt: reservation.createdAt.toIso8601String(),
        updatedAt: reservation.updatedAt.toIso8601String(),
        gares: reservation.gares,
        utilisateur: Utilisateur.fromJson(reservation.utilisateur),
        paiement: Paiement.fromJson(reservation.paiement),
      ),
      tarrification: Tarrification.fromJson(reservation.arret['tarification']),
    );
  }

  // Fonction pour rafraîchir les données
  Future<void> _refreshData() async {
    await _loadReservations();
  }

  // Fonction pour réinitialiser les filtres
  void _resetFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _startDateController.clear();
      _endDateController.clear();
    });
    _applyDateFilter(); // Utilise _applyDateFilter pour la réinitialisation
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Historique des Réservations'),
            if (_reservationCount > 0)
              Text(
                '$_reservationCount réservation${_reservationCount > 1 ? 's' : ''} trouvée${_reservationCount > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        toolbarHeight: _reservationCount > 0 ? 90 : 80,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              color: Colors.grey[100],
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _startDateController,
                          style: const TextStyle(color: Colors.black),
                          decoration: InputDecoration(
                            labelText: 'Date de début',
                            labelStyle: const TextStyle(color: Colors.black54),
                            suffixIcon: IconButton(
                              icon: const Icon(
                                Icons.calendar_today,
                                color: Colors.black,
                              ),
                              onPressed: () => _selectDate(context, true),
                            ),
                            border: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black54),
                            ),
                            enabledBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black54),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black),
                            ),
                          ),
                          readOnly: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _endDateController,
                          style: const TextStyle(color: Colors.black),
                          decoration: InputDecoration(
                            labelText: 'Date de fin',
                            labelStyle: const TextStyle(color: Colors.black54),
                            suffixIcon: IconButton(
                              icon: const Icon(
                                Icons.calendar_today,
                                color: Colors.black,
                              ),
                              onPressed: _startDate == null
                                  ? null
                                  : () => _selectDate(context, false),
                            ),
                            border: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black54),
                            ),
                            enabledBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black54),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black),
                            ),
                          ),
                          readOnly: true,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.filter_alt_off,
                          color: Colors.black,
                        ),
                        tooltip: 'Réinitialiser les filtres',
                        onPressed: _resetFilters,
                      ),
                    ],
                  ),
                  if (_startDate != null || _endDate != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        '${_filteredReservations.length} réservation${_filteredReservations.length > 1 ? 's' : ''} trouvée${_filteredReservations.length > 1 ? 's' : ''} pour la période sélectionnée',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<reservation_model.Reservation>>(
                future: _reservationsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return _buildErrorWidget(snapshot);
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return _buildNoDataWidget();
                  } else {
                    return _buildReservationsList(snapshot.data!);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(
    AsyncSnapshot<List<reservation_model.Reservation>> snapshot,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 50),
            const SizedBox(height: 16),
            Text(
              'Erreur',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: Colors.black),
            ),
            const SizedBox(height: 8),
            Text(
              snapshot.error.toString().replaceAll('Exception: ', ''),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
            if (snapshot.error.toString().contains('session a expiré') ||
                snapshot.error.toString().contains('token'))
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    AuthService.logout().then((_) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(),
                        ),
                        (route) => false,
                      );
                    });
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Se reconnecter'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDataWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history_toggle_off, size: 50, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Aucune réservation trouvée',
            style: TextStyle(fontSize: 16, color: Colors.black),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualiser'),
          ),
        ],
      ),
    );
  }

  Widget _buildReservationsList(List<reservation_model.Reservation> data) {
    // Toujours utiliser _filteredReservations qui est mis à jour par _applyDateFilter
    final reservations = _filteredReservations;

    return ListView.builder(
      itemCount: reservations.length,
      itemBuilder: (context, index) {
        final reservation = reservations[index];
        return Card(
          color: Colors.white,
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: ListTile(
            title: Text(
              'Réservation #${reservation.numeroReservation}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Passager: ${_getPassengerName(reservation)}',
                  style: const TextStyle(fontSize: 14, color: Colors.black),
                ),
                Text(
                  'Place: ${reservation.numeroPlace}',
                  style: const TextStyle(fontSize: 14, color: Colors.black),
                ),
                Text(
                  'Date: ${_dateFormat.format(reservation.createdAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              final ticketDetails = _convertToTicketDetails(reservation);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      TicketDetailsScreen(ticketDetails: ticketDetails),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _getPassengerName(reservation_model.Reservation reservation) {
    if (reservation.nomComplet?.isNotEmpty == true) {
      return reservation.nomComplet!;
    }

    final nom = reservation.utilisateur['nom'] ?? '';
    final prenom = reservation.utilisateur['prenom'] ?? '';
    final fullName = '$nom $prenom'.trim();

    return fullName.isNotEmpty ? fullName : 'Non renseigné';
  }
}
