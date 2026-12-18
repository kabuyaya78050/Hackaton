
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';

class AccountService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static Future<Map<String, dynamic>> getAccountSummary() async {
    final token = await _storage.read(key: 'access_token');

    if (token == null || token.isEmpty) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    final response = await ApiService.get(
      '/api/account/summary',
      token: token,
    );

    if (response is! Map) {
      throw Exception('Réponse invalide du serveur.');
    }

    return Map<String, dynamic>.from(response);
  }
}
