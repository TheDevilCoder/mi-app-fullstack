import 'dart:convert';

import '../config/app_config.dart';
import 'api_client_service.dart';

class StoreService {
  Future<List<dynamic>> getStore() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/store",
      useAuth: true,
    );

    print("🔥 STORE STATUS: ${response.statusCode}");
    print("🔥 STORE BODY: ${response.body}");

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Error cargando tienda: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is List) {
      return decoded;
    }

    if (decoded is Map && decoded["data"] is List) {
      return decoded["data"];
    }

    throw Exception(
      "Formato inválido de store",
    );
  }

  Future<Map<String, dynamic>> buyPacks({
    required int packQuantity,
  }) async {
    final response = await ApiClient.post(
      "${AppConfig.baseUrl}/store/buy",
      {
        "pack_quantity": packQuantity,
      },
      useAuth: true,
    );

    print("🔥 BUY STATUS: ${response.statusCode}");
    print("🔥 BUY BODY: ${response.body}");

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        response.body,
      );
    }

    return jsonDecode(
      response.body,
    );
  }
}
