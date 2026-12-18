
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service.dart';

class AuthService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  // Inscription du client
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String pin,
  }) async {
    return await ApiService.post(
      '/api/auth/register',
      {
        'full_name': fullName,
        'email': email,
        'password': password,
        'pin': pin,
      },
    );
  }

  // Connexion du client
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/api/auth/login',
      {
        'email': email,
        'password': password,
      },
    );

    final token = response['access_token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('Le serveur n’a pas retourné de jeton.');
    }

    await _storage.write(
      key: 'access_token',
      value: token.toString(),
    );

    return response;
  }

  // Récupérer le JWT
  static Future<String?> getToken() async {
    return await _storage.read(key: 'access_token');
  }

  // Déconnexion
  static Future<void> logout() async {
    await _storage.delete(key: 'access_token');
  }

  // Récupérer le profil connecté
  static Future<Map<String, dynamic>> getProfile() async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Vous devez vous connecter.');
    }

    return await ApiService.get(
      '/api/auth/me',
      token: token,
    );
  }
}
