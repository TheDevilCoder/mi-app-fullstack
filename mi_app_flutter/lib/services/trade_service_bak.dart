import 'dart:convert';

import '../config/app_config.dart';
import 'api_client_service.dart';

class TradeService {
  // =========================
  // GET SENT
  // =========================
  static Future<List<dynamic>> getSent() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/trades/sent",
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }

    return jsonDecode(response.body);
  }

  // =========================
  // GET RECEIVED
  // =========================
  static Future<List<dynamic>> getReceived() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/trades/received",
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }

    return jsonDecode(response.body);
  }

  // =========================
  // ACCEPT TRADE
  // =========================
  static Future<void> acceptTrade({
    required int tradeId,
    required int figuritaId,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/trades/accept",
      {
        "trade_id": tradeId,
        "figurita_id": figuritaId,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }

  // =========================
  // COMPLETE TRADE
  // =========================
  static Future<void> completeTrade(int tradeId) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/trades/complete",
      {
        "trade_id": tradeId,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }
}
