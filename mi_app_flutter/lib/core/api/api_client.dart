import 'dart:convert';
import 'package:http/http.dart' as http;

import '../api_exception.dart';
import '../../services/token_storage_service.dart';

class ApiClient {
  static const String baseUrl = "http://localhost:8080";

  static Future<Map<String, dynamic>> get(
    String path,
  ) async {
    final token = await TokenStorage.getAccessToken();

    final response = await http.get(
      Uri.parse("$baseUrl$path"),
      headers: {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
    );

    return _handle(response);
  }

  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final token = await TokenStorage.getAccessToken();

    final response = await http.post(
      Uri.parse("$baseUrl$path"),
      headers: {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );

    return _handle(response);
  }

  static Map<String, dynamic> _handle(
    http.Response response,
  ) {
    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw ApiException(
      code: data["code"] ?? "UNKNOWN_ERROR",
      message: data["message"] ?? "Error inesperado",
    );
  }
}
