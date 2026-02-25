import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:betro_agent_controller/models/agent.dart';

class AuthService {
  static const String _agentKey = 'agent_data';
  static const String _tokenKey = 'auth_token';

  static Future<void> saveAgent(Agent agent) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_agentKey, jsonEncode(agent.toJson()));
    await prefs.setString(_tokenKey, agent.token);
    print('Agent et token sauvegardés avec succès');
    print('Token sauvegardé: ${agent.token}');
  }

  static Future<Agent?> getCurrentAgent() async {
    final prefs = await SharedPreferences.getInstance();
    final agentData = prefs.getString(_agentKey);
    if (agentData != null) {
      return Agent.fromJson(jsonDecode(agentData));
    }
    return null;
  }

  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      print('Récupération du token: ${token != null ? 'succès' : 'échec'}');
      return token;
    } catch (e) {
      print('Erreur lors de la récupération du token: $e');
      return null;
    }
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_agentKey);
    await prefs.remove(_tokenKey);
  }
}
