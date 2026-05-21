import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiErrorParser {
  static String parse(dynamic error) {
    try {
      // Caso 1: error viene como http.Response
      if (error is http.Response) {
        final body = jsonDecode(error.body);

        if (body is Map && body["error"] != null) {
          return body["error"];
        }

        return "Error inesperado";
      }

      // Caso 2: error viene como Exception con string JSON
      final text = error.toString();

      final jsonStart = text.indexOf("{");
      if (jsonStart != -1) {
        final jsonPart = text.substring(jsonStart);
        final decoded = jsonDecode(jsonPart);

        if (decoded["error"] != null) {
          return decoded["error"];
        }
      }

      return text;
    } catch (_) {
      return "Error inesperado";
    }
  }
}
