import 'dart:convert';
import 'package:http/http.dart' as http;

import 'token_storage_service.dart';
import '../config/app_config.dart';

class ApiClient {
  static Future<http.Response> get(
    String url, {
    bool useAuth = true,
  }) async {
    return _request(() async {
      final headers = await _buildHeaders(
        useAuth: useAuth,
      );

      return http.get(
        Uri.parse(url),
        headers: headers,
      );
    });
  }

  static Future<http.Response> post(
    String url,
    Map body, {
    bool useAuth = true,
  }) async {
    return _request(() async {
      final headers = await _buildHeaders(
        useAuth: useAuth,
      );

      return http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
    });
  }

  static Future<Map<String, String>> _buildHeaders({
    bool useAuth = true,
  }) async {
    final headers = {
      "Content-Type": "application/json",
    };

    if (useAuth) {
      final token = await TokenStorage.getAccessToken();

      if (token != null) {
        headers["Authorization"] = "Bearer $token";
      }
    }

    return headers;
  }

  static Future<http.Response> _request(
    Future<http.Response> Function() request,
  ) async {
    try {
      var response = await request();

      if (response.statusCode == 401) {
        final refreshed = await _refreshToken();

        if (refreshed) {
          response = await request();
        }
      }

      return response;
    } catch (e) {
      throw Exception(
        "NETWORK_ERROR",
      );
    }
  }

  static Future<bool> _refreshToken() async {
    final refreshToken = await TokenStorage.getRefreshToken();

    if (refreshToken == null) {
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse(
          "${AppConfig.baseUrl}/refresh",
        ),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "refresh_token": refreshToken,
        }),
      );

      if (response.statusCode != 200) {
        await TokenStorage.clear();

        return false;
      }

      final data = jsonDecode(response.body);

      await TokenStorage.saveTokens(
        accessToken: data["access_token"],
        refreshToken: refreshToken,
      );

      return true;
    } catch (_) {
      await TokenStorage.clear();

      return false;
    }
  }
}
