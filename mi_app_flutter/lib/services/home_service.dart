import 'dart:convert';

import '../config/app_config.dart';
import 'api_client_service.dart';
import '../core/api_exception.dart';

class HomeService {
  // =========================
  // PACKS
  // =========================

  static Future<List<dynamic>> getMyPacks() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/my-packs",
      useAuth: true,
    );

    final data = jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        code: "PACKS_ERROR",
        message: "No se pudieron obtener los packs",
      );
    }

    if (data is! List) {
      throw ApiException(
        code: "INVALID_RESPONSE",
        message: "Respuesta inválida de packs",
      );
    }

    return data;
  }

  static Future<Map<String, dynamic>> openPack(
    int userPackId,
  ) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/open-pack",
      {
        "user_pack_id": userPackId,
      },
      useAuth: true,
    );

    return _parseMap(response);
  }

  // =========================
  // ALBUM
  // =========================

  static Future<Map<String, dynamic>> getAlbum() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/album",
      useAuth: true,
    );

    return _parseMap(response);
  }

  // =========================
  // HOME DASHBOARD
  // =========================

  static Future<Map<String, dynamic>> getDashboard() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/home/dashboard",
      useAuth: true,
    );

    return _parseMap(response);
  }

  // =========================
  // MARK TRADE EVENTS AS READ
  // =========================

  static Future<void> markTradeEventsAsRead() async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/trades/read-events",
      {},
      useAuth: true,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        code: "TRADE_NOTIFICATIONS_ERROR",
        message: "No se pudieron marcar las notificaciones como leídas",
      );
    }
  }

  // =========================
  // MAP PARSER
  // =========================

  static Map<String, dynamic> _parseMap(
    dynamic response,
  ) {
    try {
      final data = jsonDecode(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          code: data["code"] ?? "ERROR",
          message: data["message"] ?? "Error inesperado",
        );
      }

      if (data is! Map<String, dynamic>) {
        throw ApiException(
          code: "INVALID_RESPONSE",
          message: "Respuesta inválida del servidor",
        );
      }

      return data;
    } catch (e) {
      if (e is ApiException) rethrow;

      throw ApiException(
        code: "NETWORK_ERROR",
        message: "No se pudo conectar con el servidor",
      );
    }
  }
}
