import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/validators.dart';
import '../widgets/password_field.dart';
import '../core/api_exception.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool loading = false;

  String? registerError;
  String? emailError;
  String? passwordError;

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      loading = true;
      registerError = null;
      emailError = null;
      passwordError = null;
    });

    try {
      await AuthService.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      // UX FIX: limpiar estado antes de salir
      nameController.clear();
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();

      registerError = null;
      emailError = null;
      passwordError = null;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Usuario creado 🚀"),
        ),
      );

      // UX FIX: volver limpio al login
      Navigator.pushNamedAndRemoveUntil(
        context,
        "/login",
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        switch (e.code) {
          case "USER_ALREADY_EXISTS":
            emailError = "El email ya está registrado";
            break;

          case "INVALID_EMAIL":
            emailError = "Email inválido";
            break;

          case "WEAK_PASSWORD":
            passwordError = "La contraseña no cumple los requisitos";
            break;

          default:
            registerError =
                e.message.isNotEmpty ? e.message : "Error al crear usuario";
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        registerError = "Error inesperado";
      });
    } finally {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Crear cuenta"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: nameController,
                  validator: Validators.required,
                  decoration: const InputDecoration(
                    labelText: "Nombre",
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: emailController,
                  validator: Validators.email,
                  decoration: InputDecoration(
                    labelText: "Email",
                    errorText: emailError,
                  ),
                ),
                const SizedBox(height: 10),
                PasswordField(
                  controller: passwordController,
                  label: "Password",
                  validator: Validators.password,
                ),
                const SizedBox(height: 10),
                PasswordField(
                  controller: confirmPasswordController,
                  label: "Repetir Password",
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Repetí la contraseña";
                    }

                    if (value != passwordController.text) {
                      return "Las contraseñas no coinciden";
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 10),
                if (passwordError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      passwordError!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                if (registerError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      registerError!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : register,
                    child: loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(),
                          )
                        : const Text("Crear cuenta"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
