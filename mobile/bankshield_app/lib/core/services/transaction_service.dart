
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service.dart';

class TransactionService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static Future<String> _getToken() async {
    final token = await _storage.read(key: 'access_token');

    if (token == null || token.isEmpty) {
      throw Exception('Votre session a expiré. Connectez-vous.');
    }

    return token;
  }

  // TRANSFERT
  static Future<Map<String, dynamic>> transfer({
    required String receiverAccountNumber,
    required String amount,
    required String pin,
    String? description,
  }) async {
    final token = await _getToken();

    final response = await ApiService.post(
      '/api/transactions/transfer',
      {
        'receiver_account_number': receiverAccountNumber,
        'amount': amount,
        'pin': pin,
        'description': description,
      },
      token: token,
    );

    return Map<String, dynamic>.from(response);
  }

  // PAIEMENT
  static Future<Map<String, dynamic>> payment({
    required String merchantName,
    required String amount,
    required String pin,
    String? description,
  }) async {
    final token = await _getToken();

    final response = await ApiService.post(
      '/api/transactions/payment',
      {
        'merchant_name': merchantName,
        'amount': amount,
        'pin': pin,
        'description': description,
      },
      token: token,
    );

    return Map<String, dynamic>.from(response);
  }

  // DÉPÔT SIMULÉ
  static Future<Map<String, dynamic>> deposit({
    required String amount,
    required String pin,
    String? description,
  }) async {
    final token = await _getToken();

    final response = await ApiService.post(
      '/api/transactions/deposit',
      {
        'amount': amount,
        'pin': pin,
        'description': description,
      },
      token: token,
    );

    return Map<String, dynamic>.from(response);
  }

  // RETRAIT SIMULÉ
  static Future<Map<String, dynamic>> withdrawal({
    required String amount,
    required String pin,
    String? description,
  }) async {
    final token = await _getToken();

    final response = await ApiService.post(
      '/api/transactions/withdrawal',
      {
        'amount': amount,
        'pin': pin,
        'description': description,
      },
      token: token,
    );

    return Map<String, dynamic>.from(response);
  }

  // HISTORIQUE
  static Future<List<Map<String, dynamic>>> getHistory() async {
    final token = await _getToken();

    final response = await ApiService.get(
      '/api/transactions/history',
      token: token,
    );

    return List<Map<String, dynamic>>.from(response);
  }
}
