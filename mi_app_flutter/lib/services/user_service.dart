// Archivo: user_service.dart

import 'dart:convert';

import '../config/app_config.dart';
import 'api_client_service.dart';
import '../models/user_discovery.dart';

class UserService {
  // =========================
  // GET USERS DISCOVERY
  // =========================

  static Future<List<UserDiscovery>> getUsersDiscovery() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/users/discover",
    );

    print("STATUS USERS DISCOVER:");
    print(response.statusCode);

    print("BODY USERS DISCOVER:");
    print(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        response.body,
      );
    }

    final List<dynamic> data = jsonDecode(
      response.body,
    );

    print("USERS DISCOVERY JSON:");
    print(data);

    return data
        .map(
          (item) => UserDiscovery.fromJson(item),
        )
        .toList();
  }

  // =========================
  // CREATE USER
  // =========================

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

// =========================
// GET USER FIGURITAS
// =========================

  static Future<List<dynamic>> getUserFiguritas(
    int userId,
  ) async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/user-figuritas?user_id=$userId",
    );

    if (response.statusCode != 200) {
      throw Exception(
        response.body,
      );
    }

    final decoded = jsonDecode(
      response.body,
    );

    if (decoded is List) {
      return decoded;
    }

    throw Exception(
      "Formato inválido user figuritas",
    );
  }

// =========================
// CreateTrade
// =========================
  static Future<void> createTrade({
    required int tenantId,
    required int toUserId,
    required int requestedFiguritaId,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/trades/create",
      {
        "tenant_id": tenantId,
        "to_user_id": toUserId,
        "requested_figurita_id": requestedFiguritaId,
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.body);
    }
  }
}
