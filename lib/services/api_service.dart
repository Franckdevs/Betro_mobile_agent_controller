import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:betro_agent_controller/services/auth_service.dart';

class ApiService {
  //static const String baseUrl = 'http://192.168.95.83:8000/api';
  static const String baseUrl = 'http://172.20.10.7:8000/api';

  static final ApiService _instance = ApiService._internal();
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  factory ApiService() => _instance;

  ApiService._internal();

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: _headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur: ${response.statusCode} - ${response.body}');
    }
  }

  Future<Map<String, dynamic>> validateTicket(String ticketNumber) async {
    print('Début de validateTicket pour le ticket: $ticketNumber');
    try {
      print('Récupération du token...');
      final token = await AuthService.getToken();

      print('=== DÉTAILS DU TOKEN ===');
      print(
        'Token récupéré: ${token != null ? '*****' + token.substring(token.length - 5) : 'null'}',
      );
      print('Token est null: ${token == null}');
      print('Token est vide: ${token?.isEmpty ?? true}');
      print('========================');

      if (token == null || token.isEmpty) {
        print('ERREUR: Aucun token d\'authentification trouvé');
        throw Exception('Aucun token d\'authentification trouvé');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/scanner_ticket_avec_code'),
        body: jsonEncode({'ticket_number': ticketNumber, 'token': token}),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur lors de la validation du ticket: $e');
    }
  }

  Future<bool> validateToken(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/validate-token'),
        headers: {
          ..._headers,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'token': token}),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        return responseData['exists'] == true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
