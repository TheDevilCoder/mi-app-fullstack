import 'dart:convert';

import '../config/app_config.dart';
import '../models/trade.dart';
import 'api_client_service.dart';

class TradeService {
  // =========================
  // GET SENT
  // =========================
  static Future<List<Trade>> getSent() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/trades/sent",
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }

    final List<dynamic> data = jsonDecode(
      response.body,
    );

    return data
        .map(
          (item) => Trade.fromJson(item),
        )
        .toList();
  }

  // =========================
  // GET RECEIVED
  // =========================
  static Future<List<Trade>> getReceived() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/trades/received",
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }

    final List<dynamic> data = jsonDecode(
      response.body,
    );

    return data
        .map(
          (item) => Trade.fromJson(item),
        )
        .toList();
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

// =========================
// CREATE TRADE
// =========================

  static Future<void> createTrade({
    required int targetId,
    required int requestedFiguritaId,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/trades/create",
      {
        "tenant_id": 1,
        "to_user_id": targetId,
        "requested_figurita_id": requestedFiguritaId,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }

  // =========================
// COUNTER OFFER
// =========================

  static Future<void> counterOffer({
    required int tradeId,
    required int figuritaId,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/trades/counter-offer",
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
// CONFIRM TRADE
// =========================

  static Future<void> confirmTrade({
    required int tradeId,
    required bool accept,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/trades/confirm",
      {
        "trade_id": tradeId,
        "accept": accept,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }

// =========================
// REJECT TRADE
// =========================

  static Future<void> rejectTrade({
    required int tradeId,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/trades/reject",
      {
        "trade_id": tradeId,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }
}
