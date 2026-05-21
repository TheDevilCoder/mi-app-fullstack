// Archivo: user_service.dart

import 'dart:convert';

import '../config/app_config.dart';
import 'api_client_service.dart';

class UserService {
  static Future<List<dynamic>> getUsers() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/users",
    );

    if (response.statusCode != 200) {
      throw Exception(
        response.body,
      );
    }

    return jsonDecode(
      response.body,
    );
  }

  static Future<void> createUser({
    required String name,
    required String email,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/users",
      {
        "name": name,
        "email": email,
      },
    );

    if (response.statusCode != 201) {
      throw Exception(
        response.body,
      );
    }
  }
}
