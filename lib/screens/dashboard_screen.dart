import 'package:flutter/material.dart';
import 'package:betro_agent_controller/models/agent.dart';
import 'package:betro_agent_controller/models/ticket_details.dart';
import 'package:betro_agent_controller/screens/qr_scanner_page.dart';
import 'package:betro_agent_controller/screens/login_page.dart';
import 'package:betro_agent_controller/screens/reservation_history_screen.dart';
import 'package:betro_agent_controller/screens/client_list_screen.dart';
import 'package:betro_agent_controller/screens/settings_screen.dart';
import 'package:betro_agent_controller/services/api_service.dart';
import 'package:betro_agent_controller/services/auth_service.dart';

class DashboardScreen extends StatefulWidget {
  final Agent agent;

  const DashboardScreen({Key? key, required this.agent}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Agent _agent;
  final ApiService _apiService = ApiService();

  // État pour les statistiques
  Map<String, dynamic> _stats = {
    'nombreReservation': 0,
    'nombrePaiement': 0,
    'montant_total': 0,
  };
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _agent = widget.agent;
    _checkAuthStatus();
    _loadStatistics();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Ne pas vérifier immédiatement pour éviter les boucles de redirection
    await Future.delayed(const Duration(milliseconds: 100));

    final token = await AuthService.getToken();

    // Afficher le token dans la console pour débogage
    print('Token sauvegardé: $token');

    if (token == null || token.isEmpty) {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
      return;
    }

    try {
      // Vérifier si le token est toujours valide côté serveur
      final isValid = await _apiService.validateToken(token);
      if (!isValid) {
        await AuthService.logout();
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      // En cas d'erreur de connexion, on ne déconnecte pas l'utilisateur
      // pour éviter les déconnexions intempestives
      debugPrint('Erreur lors de la vérification du token: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.green,
        toolbarHeight: 80, // Increased height
        elevation: 0,
        // leading: IconButton(
        //   icon: const Icon(Icons.menu, color: Colors.white),
        //   onPressed: () {
        //     // TODO: Add drawer toggle functionality
        //   },
        // ),
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 40,
              width: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            Text(
              '${_agent.prenom} ${_agent.nom}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          // Bouton d'historique
          // IconButton(
          //   icon: const Icon(Icons.history, color: Colors.white),
          //   onPressed: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (context) => const ReservationHistoryScreen(),
          //       ),
          //     );
          //   },
          // ),
          const SizedBox(width: 8),
          // Bouton des paramètres
          // IconButton(
          //   icon: const Icon(Icons.settings, color: Colors.white),
          //   onPressed: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(builder: (context) => const SettingsScreen()),
          //     );
          //   },
          // ),
          const SizedBox(width: 8),
          // Bouton de déconnexion
          Container(
            margin: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
            child: ElevatedButton(
              onPressed: () async {
                await _showLogoutConfirmation(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Betro',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios, size: 12, color: Colors.black),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQrScannerSection(),
              const SizedBox(height: 24),
              _buildWelcomeCard(),
              const SizedBox(height: 20),
              _buildStatsCard(),
              const SizedBox(height: 30),
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  void _showFullScreenLogo(String? logoUrl) {
    if (logoUrl == null || logoUrl.isEmpty) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4,
              child: Image.network(logoUrl, fit: BoxFit.contain),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget _buildWelcomeCard() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => _showFullScreenLogo(_agent.compagnie?.logoUrl),
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFFFFD700),
                    radius: 40,
                    child: _agent.compagnie?.logoUrl?.isNotEmpty == true
                        ? ClipOval(
                            child: Image.network(
                              _agent.compagnie!.logoUrl,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildAgentInitials(),
                            ),
                          )
                        : _buildAgentInitials(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bienvenue, ${_agent.prenom}!',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      if (_agent.compagnie != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _agent.compagnie!.nomComplet,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (_agent.compagnie!.telephone.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone,
                                size: 14,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _agent.compagnie!.telephone,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                      const SizedBox(height: 4),
                      Text(
                        _agent.email,
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_agent.compagnie?.adresse?.isNotEmpty ?? false) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _agent.compagnie!.adresse,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAgentInitials() {
    return Text(
      '${_agent.prenom[0]}${_agent.nom[0]}'.toUpperCase(),
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Future<void> _loadStatistics() async {
    try {
      setState(() {
        _isLoadingStats = true;
      });

      final token = await AuthService.getToken();
      if (token == null) return;

      final response = await _apiService.post(
        'statistique',
        body: {'token': token},
      );

      if (mounted && response['success'] == true) {
        setState(() {
          _stats = response;
        });
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement des statistiques: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  Widget _buildStatsCard() {
    return Card(
      color: Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Statistiques du jour',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: _isLoadingStats
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, color: Color(0xFFFFD700)),
                  onPressed: _isLoadingStats ? null : _loadStatistics,
                  tooltip: 'Actualiser les statistiques',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _isLoadingStats
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // _buildStatItem(
                      //   'Ventes',
                      //   '${_stats['nombrePaiement']}',
                      //   Icons.shopping_cart,
                      // ),
                      _buildStatItem(
                        'Réservations',
                        '${_stats['nombreReservation']}',
                        Icons.assignment,
                      ),
                      _buildStatItem(
                        'Montant',
                        '${_stats['montant_total']} FCFA',
                        Icons
                            .attach_money, // Nous allons ignorer cette icône dans _buildStatItem
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: label == 'Montant'
              ? const Text(
                  'FCFA',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : Icon(icon, color: const Color(0xFFFFD700), size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  Widget _buildQuickActionButton(
    String label,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap:
          onTap ??
          () {
            if (label == 'Clients') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ClientListScreen(),
                ),
              );
            }
            // Add other button actions here if needed
          },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.black, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _showLogoutConfirmation(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: const BorderSide(color: Color(0xFFFFD700), width: 2.0),
          ),
          backgroundColor: Colors.white,
          title: const Text(
            'Confirmer la déconnexion',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black, // blue.shade700
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Êtes-vous sûr de vouloir vous déconnecter ?',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Annuler',
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD700),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () async {
                    Navigator.of(context).pop(); // Fermer la boîte de dialogue
                    await _performLogout(context);
                  },
                  child: const Text(
                    'Se déconnecter',
                    style: TextStyle(
                      color: Color.fromARGB(
                        255,
                        255,
                        255,
                        255,
                      ), // blue.shade700
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _performLogout(BuildContext context) async {
    try {
      // Utiliser le AuthService pour gérer la déconnexion
      await AuthService.logout();

      // Naviguer vers la page de connexion en supprimant toutes les routes précédentes
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false, // Supprime toutes les routes
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la déconnexion: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actions rapides',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildQuickActionButton('Clients', Icons.people_outline),
            _buildQuickActionButton(
              'Historique',
              Icons.history,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReservationHistoryScreen(),
                  ),
                );
              },
            ),
            _buildQuickActionButton(
              'Paramètres',
              Icons.settings,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQrScannerSection() {
    return const _QrScannerSection();
  }
}

class _QrScannerSection extends StatefulWidget {
  const _QrScannerSection({Key? key}) : super(key: key);

  @override
  _QrScannerSectionState createState() => _QrScannerSectionState();
}

class _QrScannerSectionState extends State<_QrScannerSection> {
  final TextEditingController _ticketController = TextEditingController();
  bool _isValidating = false; // État pour gérer le chargement de la validation

  @override
  void dispose() {
    _ticketController.dispose();
    super.dispose();
  }

  Future<void> _scanTicket() async {
    if (!mounted) return;

    final String? scannedCode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => const QRScannerPage()),
    );

    if (scannedCode != null && mounted) {
      _ticketController.text = scannedCode;
      _validateTicket();
    }
  }

  Future<void> _validateTicket() async {
    if (_ticketController.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer un numéro de ticket')),
      );
      return;
    }

    try {
      setState(() {
        _isValidating = true; // Activer l'état de chargement
      });

      // Récupérer le token via AuthService
      final token = await AuthService.getToken();

      print('=== DEBUG TOKEN ===');
      print(
        'Token récupéré via AuthService: ${token != null ? '*****${token.substring(token.length - 5)}' : 'null'}',
      );

      if (token == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur: Aucun token d\'authentification trouvé'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Prepare request body
      final Map<String, dynamic> requestBody = {
        'token': token,
        'numero_reservation': _ticketController.text,
      };

      // Make API call
      try {
        final apiService = ApiService();
        final responseData = await apiService.post(
          'scanner_ticket_avec_code',
          body: requestBody,
        );

        if (!mounted) return;

        if (responseData['success'] == true) {
          // Convert response to TicketDetails object
          final ticketDetails = TicketDetails.fromJson(responseData);

          // Navigate to TicketDetailsScreen
          if (!mounted) return;
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  TicketDetailsScreen(ticketDetails: ticketDetails),
            ),
          );
        } else {
          // Show error message from API
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                responseData['message'] ??
                    'Erreur lors de la validation du ticket',
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur API: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isValidating = false; // Désactiver l'état de chargement
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // const Icon(
                //   Icons.qr_code_scanner,
                //   size: 40,
                //   color: Color(0xFFFFD700),
                // ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _scanTicket,
                  icon: const Icon(Icons.qr_code_scanner, color: Colors.black),
                  label: const Text(
                    'Scanner',
                    style: TextStyle(color: Colors.black),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD700),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Entrer N° Ticket',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _ticketController,
              style: const TextStyle(
                color: Colors.black87,
              ), // Texte en noir sur fond blanc
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFFFFD700),
                    width: 2.0,
                  ), // Bordure jaune
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                hintText: 'XXXXXXXXXX',
                hintStyle: TextStyle(
                  color: Colors.grey[600],
                ), // Texte d'aide en gris foncé
                labelStyle: const TextStyle(color: Colors.white),
                floatingLabelStyle: const TextStyle(color: Colors.white),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _validateTicket,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isValidating
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Valider',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build info row
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: const Color(0xFF1976D2), // blue.shade700
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  // Helper method to build route information
  Widget _buildRouteInfo(Tarrification tarrification) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Itinéraire:',
          style: TextStyle(
            color: const Color(0xFF1976D2), // blue.shade700
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.location_on, size: 16, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${tarrification.villeDepart.nomVille} → ${tarrification.villeArrivee.nomVille}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.directions_bus, size: 16, color: Colors.blue),
            const SizedBox(width: 8),
            Text(
              'Compagnie: ${tarrification.compagnie.nomCompletCompagnies}',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.class_, size: 16, color: Colors.orange),
            const SizedBox(width: 8),
            Text(
              'Classe: ${tarrification.classe.nom}',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }
}

class TicketDetailsScreen extends StatelessWidget {
  final TicketDetails ticketDetails;

  const TicketDetailsScreen({Key? key, required this.ticketDetails})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final reservation = ticketDetails.reservation;
    final tarrification = ticketDetails.tarrification;
    final paiement = reservation.paiement;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Le ticket a été validé avec succès.'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec le logo et le nom de la compagnie
            _buildCompanyHeader(tarrification.compagnie),
            const SizedBox(height: 20),

            // Informations du ticket
            _buildSectionTitle('Informations du Ticket'),
            _buildInfoRow('N° Réservation', reservation.numeroReservation),
            _buildInfoRow('Classe', tarrification.classe.nom),
            _buildInfoRow('N° Place', '${reservation.numeroPlace}'),
            const SizedBox(height: 10),

            // Itinéraire
            _buildSectionTitle('Itinéraire'),
            _buildRouteInfo(tarrification),
            const SizedBox(height: 10),

            // Informations du passager
            _buildSectionTitle('Passager'),
            _buildInfoRow(
              'Nom Complet',
              reservation.nomComplet?.isNotEmpty == true
                  ? reservation.nomComplet
                  : '${reservation.utilisateur?.prenom ?? ''} ${reservation.utilisateur?.nom ?? ''}'
                        .trim(),
            ),
            _buildInfoRow(
              'Téléphone',
              reservation.telephoneProprietaire?.isNotEmpty == true
                  ? reservation.telephoneProprietaire
                  : reservation.utilisateur?.telephone ?? 'Non renseigné',
            ),
            const SizedBox(height: 10),

            // Informations de paiement
            _buildSectionTitle('Paiement'),
            _buildInfoRow('Montant', '${paiement.montant} FCFA'),
            _buildInfoRow('Moyen de paiement', paiement.moyenPaiement),
            _buildInfoRow('Référence', paiement.referencePaiement),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanyHeader(Compagnie compagnie) {
    return Card(
      elevation: 2,
      color: Colors.grey[50],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Logo de la compagnie
            if (compagnie.logoCompagnies.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  compagnie.logoCompagnies,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.bus_alert, size: 40, color: Colors.grey),
                ),
              )
            else
              const Icon(Icons.bus_alert, size: 40, color: Colors.grey),

            const SizedBox(width: 16),

            // Nom de la compagnie
            Expanded(
              child: Text(
                compagnie.nomCompletCompagnies,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.green[700],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.black,
                fontSize: 14,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteInfo(Tarrification tarrification) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      color: Colors.grey[50],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _buildLocationRow(
                Icons.location_on,
                tarrification.villeDepart.nomVille,
                'Départ',
              ),
            ),
            const Icon(Icons.arrow_forward, size: 20, color: Colors.grey),
            Expanded(
              child: _buildLocationRow(
                Icons.location_on,
                tarrification.villeArrivee.nomVille,
                'Arrivée',
                isRightAligned: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRow(
    IconData icon,
    String city,
    String label, {
    bool isRightAligned = false,
  }) {
    return Row(
      mainAxisAlignment: isRightAligned
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (!isRightAligned) ...[
          Icon(icon, size: 20, color: Colors.green[700]),
          const SizedBox(width: 8),
        ],
        Column(
          crossAxisAlignment: isRightAligned
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Text(
              city,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: const Color(0xFF2E7D32), // green[700]
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        if (isRightAligned) ...[
          const SizedBox(width: 8),
          Icon(icon, size: 20, color: Colors.green[700]),
        ],
      ],
    );
  }
}
