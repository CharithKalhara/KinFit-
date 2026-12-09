import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';

class AuthRepository {
  const AuthRepository(this._api);
  final ApiClient _api;

  Future<void> signIn({required String email, required String password}) async {
    _api.requireConfigured();
    try {
      final response = await _api.dio.post<Map<String, dynamic>>('auth/login', data: {'email': email, 'password': password});
      await _saveTokens(response.data);
    } on DioException catch (error) {
      throw _message(error);
    }
  }

  Future<void> register({required String name, required String email, required String password}) async {
    _api.requireConfigured();
    try {
      final response = await _api.dio.post<Map<String, dynamic>>('auth/register', data: {'name': name, 'email': email, 'password': password});
      await _saveTokens(response.data);
    } on DioException catch (error) {
      throw _message(error);
    }
  }

  Future<void> requestPasswordReset(String email) async {
    _api.requireConfigured();
    try {
      await _api.dio.post<void>('auth/forgot-password', data: {'email': email});
    } on DioException catch (error) {
      throw _message(error);
    }
  }

  Future<void> signOut() async {
    await _api.secureStorage.delete(key: ApiClient.accessTokenKey);
    await _api.secureStorage.delete(key: ApiClient.refreshTokenKey);
  }

  Future<void> _saveTokens(Map<String, dynamic>? body) async {
    final accessToken = body?['accessToken'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw const FormatException('The account service response did not contain an access token.');
    }
    await _api.secureStorage.write(key: ApiClient.accessTokenKey, value: accessToken);
    final refreshToken = body?['refreshToken'] as String?;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _api.secureStorage.write(key: ApiClient.refreshTokenKey, value: refreshToken);
    }
  }

  String _message(DioException error) {
    final body = error.response?.data;
    if (body is Map<String, dynamic> && body['message'] is String) return body['message'] as String;
    if (error.response == null) return 'Could not reach the account service. Check your connection and try again.';
    return 'We could not complete that request. Please check your details and try again.';
  }
}
