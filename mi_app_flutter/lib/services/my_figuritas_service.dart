import 'dart:convert';

import 'api_client_service.dart';
import '../config/app_config.dart';

class MyFiguritasService {
  Future<List<dynamic>> getMyFiguritas() async {
    final response = await ApiClient.get(
      "${AppConfig.baseUrl}/my-figuritas",
      useAuth: true,
    );

    print("🔥 MY FIGURITAS STATUS: ${response.statusCode}");
    print("🔥 MY FIGURITAS BODY: ${response.body}");

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Error cargando figuritas: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(
      response.body,
    );

    if (decoded is List) {
      return decoded;
    }

    if (decoded is Map && decoded["data"] is List) {
      return decoded["data"];
    }

    throw Exception(
      "Formato inválido de my figuritas",
    );
  }

  // ===========================================================
  // SOLO FIGURITAS REPETIDAS (quantity > 1)
  // ===========================================================

  Future<List<dynamic>> getRepeatedFiguritas() async {
    final figus = await getMyFiguritas();

    return figus.where((figu) {
      return (figu["quantity"] ?? 0) > 1;
    }).toList();
  }
}
