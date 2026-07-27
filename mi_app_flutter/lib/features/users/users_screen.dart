import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/user_discovery.dart';
import '../../services/user_service.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  late Future<List<UserDiscovery>> usersFuture;

  @override
  void initState() {
    super.initState();

    usersFuture = UserService.getUsersDiscovery();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Usuarios",
        ),
      ),
      body: FutureBuilder<List<UserDiscovery>>(
        future: usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
              ),
            );
          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return const Center(
              child: Text(
                "No hay usuarios disponibles",
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];

              return Card(
                margin: const EdgeInsets.only(
                  bottom: 12,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      // =========================
                      // FILA SUPERIOR
                      // =========================

                      Row(
                        children: [
                          const CircleAvatar(
                            child: Icon(
                              Icons.person,
                            ),
                          ),
                          const SizedBox(
                            width: 12,
                          ),
                          Expanded(
                            child: Text(
                              user.username,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              context.go(
                                "/users-figus",
                                extra: {
                                  "userId": user.id,
                                  "username": user.username,
                                },
                              );
                            },
                            child: const Text(
                              "Ver Figus",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      // =========================
                      // FILA INFERIOR
                      // =========================

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text(
                            "📘 ${user.albumCompletion}%",
                          ),
                          Text(
                            "🎴 ${user.totalFigus} figus",
                          ),
                          Text(
                            "🔁 ${user.duplicates} repetidas",
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
