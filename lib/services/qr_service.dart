import 'package:betro_agent_controller/services/api_service.dart';

class QrService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> connectWithQRCode(String qrValue) async {
    try {
      final response = await _apiService.get(
        'connexion_rapide_qrcode/$qrValue',
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
