import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/reset_password_screen.dart';
import 'services/token_storage_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool loading = true;
  Widget screen = const LoginScreen();

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final uri = Uri.base;

    // 🔥 RESET PASSWORD FLOW
    if (uri.path.contains("reset-password")) {
      final resetToken = uri.queryParameters['token'] ?? "";

      setState(() {
        screen = ResetPasswordScreen(
          token: resetToken,
        );
        loading = false;
      });

      return;
    }

    // 🔐 CHECK SESSION (JWT)
    final accessToken = await TokenStorage.getAccessToken();

    setState(() {
      if (accessToken != null && accessToken.isNotEmpty) {
        screen = const HomeScreen();
      } else {
        screen = const LoginScreen();
      }

      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        '/home': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
      },
      home: screen,
    );
  }
}
