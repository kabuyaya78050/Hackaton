
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8001';

  static Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _decodeResponse(http.Response response) {
    final dynamic data = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : null;

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    final message = data is Map
        ? data['detail']?.toString() ?? 'Une erreur est survenue.'
        : 'Une erreur est survenue.';

    throw Exception(message);
  }

  // Requêtes POST : inscription, connexion et opérations bancaires.
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? token,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: _headers(token: token),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      return _decodeResponse(response);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Impossible de contacter le serveur.');
    }
  }

  // Requêtes GET : profil, compte et autres données.
  static Future<dynamic> get(
    String endpoint, {
    String? token,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl$endpoint'),
            headers: _headers(token: token),
          )
          .timeout(const Duration(seconds: 15));

      return _decodeResponse(response);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Impossible de contacter le serveur.');
    }
  }
}
