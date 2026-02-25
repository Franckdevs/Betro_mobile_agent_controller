import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:betro_agent_controller/services/auth_service.dart';
import 'package:betro_agent_controller/services/api_service.dart';
import '../models/reservation.dart';

class ReservationService {
  // Utilisation de la même baseUrl que ApiService
  static const String baseUrl = ApiService.baseUrl;

  // En-têtes communs
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Future<List<Reservation>> getReservations() async {
    try {
      // Récupération du token via AuthService
      final token = await AuthService.getToken();
      print(
        ' Token récupéré: ${token != null ? '*****' + token.substring(token.length - 4) : 'null'}',
      );

      if (token == null || token.isEmpty) {
        throw Exception(
          'Aucun token d\'authentification trouvé. Veuillez vous reconnecter.',
        );
      }

      // Création des en-têtes avec le token d'authentification
      final headers = {..._headers, 'Authorization': 'Bearer $token'};

      final apiUrl = '$baseUrl/liste_deja_reservation_effectuer/$token';
      print('Appel API: $apiUrl');
      final response = await http.get(Uri.parse(apiUrl));

      print(' Réponse API (${response.statusCode}): ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));

        if (data['success'] == true) {
          final List<dynamic> reservationsJson = data['reservations'] ?? [];
          print('${reservationsJson.length} réservations récupérées');
          return reservationsJson
              .map((json) => Reservation.fromJson(json))
              .toList();
        } else {
          final errorMsg =
              data['message'] ??
              'Erreur lors de la récupération des réservations';
          print(' Erreur API: $errorMsg');
          throw Exception(errorMsg);
        }
      } else if (response.statusCode == 401) {
        // Token invalide ou expiré
        print(' Session expirée, déconnexion...');
        await AuthService.logout();
        throw Exception('Votre session a expiré. Veuillez vous reconnecter.');
      } else {
        final errorMsg =
            'Erreur serveur (${response.statusCode}): ${response.reasonPhrase}';
        print(' $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e, stackTrace) {
      print(' Erreur dans getReservations: $e');
      print('Stack trace: $stackTrace');
      rethrow; // Renvoie l'erreur pour qu'elle soit gérée par l'interface utilisateur
    }
  }
}
