import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiNotConfiguredException implements Exception {
  const ApiNotConfiguredException();
  @override
  String toString() => 'Account services are not connected yet. Please try again later.';
}

class ApiClient {
  ApiClient({String? baseUrl, Dio? dio, FlutterSecureStorage? secureStorage})
      : _baseUrl = baseUrl ?? const String.fromEnvironment('API_BASE_URL'),
        dio = dio ?? Dio(BaseOptions(
          baseUrl: _normalizedBaseUrl(baseUrl ?? const String.fromEnvironment('API_BASE_URL')),
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 18),
          sendTimeout: const Duration(seconds: 18),
          headers: {'Accept': 'application/json'},
        )),
        secureStorage = secureStorage ?? const FlutterSecureStorage() {
    this.dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await this.secureStorage.read(key: accessTokenKey);
      if (token != null && token.isNotEmpty) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    }));
  }

  static const accessTokenKey = 'kinfit.auth.access';
  static const refreshTokenKey = 'kinfit.auth.refresh';
  static String _normalizedBaseUrl(String value) {
    final selected = value.isEmpty ? 'http://10.0.2.2:8080/api/v1' : value.trim();
    return selected.endsWith('/') ? selected : '$selected/';
  }
  final String _baseUrl;
  final Dio dio;
  final FlutterSecureStorage secureStorage;
  bool get isConfigured => Uri.tryParse(_baseUrl)?.hasAuthority ?? false;

  void requireConfigured() {
    if (!isConfigured) throw const ApiNotConfiguredException();
  }
}
