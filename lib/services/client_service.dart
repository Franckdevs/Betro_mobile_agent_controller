import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:betro_agent_controller/models/client.dart';
import 'package:betro_agent_controller/services/auth_service.dart';
import 'api_service.dart';

class ClientService {
  static final ApiService _apiService = ApiService();

  // Get list of all clients
  static Future<List<Client>> getClients() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        throw Exception('Aucun token d\'authentification trouvé');
      }

      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/liste_des_client/$token'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> clientsData = data['data'] ?? [];
          return clientsData.map((json) => Client.fromJson(json)).toList();
        } else {
          throw Exception(
            'Échec du chargement des clients: ${data['message'] ?? 'Erreur inconnue'}',
          );
        }
      } else {
        throw Exception(
          'Échec du chargement des clients. Code d\'erreur: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des clients: $e');
    }
  }
}
