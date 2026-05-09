import 'package:flutter/material.dart';

import 'package:mi_app_flutter/api.dart';
import 'package:mi_app_flutter/user.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final ApiService api = ApiService();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text("Usuarios")),
        body: FutureBuilder<List<User>>(
          future: api.getUsers(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(snapshot.error.toString()),
              );
            }

            // // if (snapshot.hasError) {
            // //   return Center(child: Text("Error al cargar datos"));
            // // }

            final users = snapshot.data ?? [];

            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(users[index].name),
                  subtitle: Text(users[index].email),
                  leading: Icon(Icons.person),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
