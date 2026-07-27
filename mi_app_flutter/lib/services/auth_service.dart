import '../core/api/api_client.dart';
import 'token_storage_service.dart';

class AuthService {
  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final data = await ApiClient.post(
      "/login",
      {
        "email": email,
        "password": password,
      },
    );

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
    await ApiClient.post(
      "/users",
      {
        "name": name,
        "email": email,
        "password": password,
      },
    );
  }

  static Future<void> requestPasswordReset({
    required String email,
  }) async {
    await ApiClient.post(
      "/forgot-password",
      {
        "email": email,
      },
    );
  }

  static Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await ApiClient.post(
      "/reset-password",
      {
        "token": token,
        "newPassword": newPassword,
      },
    );
  }

  static Future<Map<String, dynamic>> getResetPasswordInfo({
    required String token,
  }) async {
    return await ApiClient.get(
      "/reset-password-info?token=$token",
    );
  }

  static Future<void> logout() async {
    await TokenStorage.clear();
  }
}
