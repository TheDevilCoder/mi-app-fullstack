import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:mi_app_flutter/user.dart';

class ApiService {
  final String baseUrl =
      kIsWeb ? "http://localhost:8080" : "http://10.0.2.2:8080";

  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => User.fromJson(e)).toList();
    } else {
      throw Exception(response.body);
      //throw Exception("Error al obtener usuarios");
    }
  }
}
