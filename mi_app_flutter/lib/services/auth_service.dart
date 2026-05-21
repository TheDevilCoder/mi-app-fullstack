import 'dart:convert';

import '../config/app_config.dart';
import 'api_client_service.dart';
import 'token_storage_service.dart';
import '../core/api_exception.dart';

class AuthService {
  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/login",
      {
        "email": email,
        "password": password,
      },
      useAuth: false,
    );

    final data = _parseResponse(response);

    await TokenStorage.saveTokens(
      accessToken: data["access_token"],
      refreshToken: data["refresh_token"],
    );
  }

  static Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/users",
      {
        "name": name,
        "email": email,
        "password": password,
      },
      useAuth: false,
    );

    _parseResponse(
      response,
      expectedStatus: 201,
    );
  }

  static Future<void> requestPasswordReset({
    required String email,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/forgot-password",
      {
        "email": email,
      },
      useAuth: false,
    );

    _parseResponse(response);
  }

  static Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/reset-password",
      {
        "token": token,
        "newPassword": newPassword,
      },
      useAuth: false,
    );

    _parseResponse(response);
  }

  static Future<Map<String, dynamic>> getResetPasswordInfo({
    required String token,
  }) async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/reset-password-info?token=$token",
      useAuth: false,
    );

    return _parseResponse(response);
  }

  static Future<void> logout() async {
    await TokenStorage.clear();
  }

  static Map<String, dynamic> _parseResponse(
    dynamic response, {
    int expectedStatus = 200,
  }) {
    try {
      final data = jsonDecode(response.body);

      if (response.statusCode != expectedStatus) {
        throw ApiException(
          code: data["code"] ?? "UNKNOWN_ERROR",
          message: data["message"] ?? "Error inesperado",
        );
      }

      return data;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }

      throw ApiException(
        code: "NETWORK_ERROR",
        message: "No se pudo conectar con el servidor",
      );
    }
  }
}
