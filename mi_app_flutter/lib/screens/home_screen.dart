import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/token_storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final api = ApiService();

  List users = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  void loadUsers() async {
    try {
      final token = await TokenStorage.getToken();

      if (token == null) return;
      print("antes");
      final data = await api.getUsers(token);
      print(data);
      print("luego");

      setState(() {
        users = data;
      });
    } catch (e) {
      print("ERROR:");
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Usuarios"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await TokenStorage.clearToken();

              if (!mounted) return;

              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: users.isEmpty
          ? const Center(
              child: Text("No hay usuarios"),
            )
          : ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];

                return ListTile(
                  title: Text(
                    (user["name"] ?? user["Name"] ?? "").toString(),
                  ),
                  subtitle: Text(
                    (user["email"] ?? user["Email"] ?? "").toString(),
                  ),
                  // title: Text(user["name"].toString()),
                  // subtitle: Text(user["email"].toString()),
                );
              },
            ),
    );
  }
}
