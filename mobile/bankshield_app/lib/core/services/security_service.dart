
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';

class SecurityService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static Future<List<Map<String, dynamic>>> getSecurityEvents() async {
    final token = await _storage.read(key: 'access_token');

    if (token == null || token.isEmpty) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    final response = await ApiService.get(
      '/api/security/events',
      token: token,
    );

    if (response is! List) {
      throw Exception('Réponse invalide du serveur.');
    }

    return response
        .map((event) => Map<String, dynamic>.from(event as Map))
        .toList();
  }
}
