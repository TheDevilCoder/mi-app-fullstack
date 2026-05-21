import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/password_validator.dart';
import '../core/api_exception.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String token;

  const ResetPasswordScreen({
    super.key,
    required this.token,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool loading = false;
  bool loadingUserInfo = true;

  bool showPassword = false;
  bool showConfirmPassword = false;

  bool invalidToken = false;

  String password = "";
  String userName = "";
  String userEmail = "";

  String? resetError;

  @override
  void initState() {
    super.initState();
    loadUserInfo();
  }

  Future<void> loadUserInfo() async {
    try {
      final data = await AuthService.getResetPasswordInfo(
        token: widget.token,
      );

      if (!mounted) return;

      setState(() {
        userName = data["name"] ?? "";
        userEmail = data["email"] ?? "";
        loadingUserInfo = false;
        invalidToken = false;
      });
    } on ApiException catch (_) {
      if (!mounted) return;

      setState(() {
        invalidToken = true;
        loadingUserInfo = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        invalidToken = true;
        loadingUserInfo = false;
      });
    }
  }

  Future<void> resetPassword() async {
    resetError = null;

    if (widget.token.isEmpty) {
      setState(() {
        resetError = "Token inválido";
      });
      return;
    }

    final passwordValue = passwordController.text;
    final confirmValue = confirmController.text;

    if (passwordValue != confirmValue) {
      setState(() {
        resetError = "Las contraseñas no coinciden";
      });
      return;
    }

    setState(() {
      loading = true;
      resetError = null;
    });

    try {
      await AuthService.resetPassword(
        token: widget.token,
        newPassword: passwordValue,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password actualizada")),
      );

      Navigator.pushReplacementNamed(context, '/login');
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        resetError = switch (e.code) {
          "TOKEN_EXPIRED" => "El enlace expiró",
          "TOKEN_INVALID" => "Token inválido",
          "WEAK_PASSWORD" => "La contraseña no cumple los requisitos",
          _ =>
            e.message.isNotEmpty ? e.message : "Error al actualizar contraseña",
        };
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        resetError = "Error inesperado";
      });
    } finally {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  Widget buildRule(bool valid, String text) {
    return Row(
      children: [
        Text(valid ? "✔" : "❌"),
        const SizedBox(width: 8),
        Text(text),
      ],
    );
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reset Password"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (loadingUserInfo)
              const CircularProgressIndicator()
            else if (invalidToken)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, size: 50),
                      const SizedBox(height: 16),
                      const Text(
                        "Token inválido o expirado",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Este enlace ya no es válido.",
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        child: const Text("Ir al login"),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              const Text("Restablecer contraseña para"),
              const SizedBox(height: 8),
              Text(
                "$userName - $userEmail",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: passwordController,
                obscureText: !showPassword,
                onChanged: (value) {
                  setState(() => password = value);
                },
                decoration: InputDecoration(
                  labelText: "Nueva contraseña",
                  suffixIcon: IconButton(
                    icon: Icon(
                      showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              buildRule(
                PasswordValidator.hasMinLength(password),
                "Mínimo ${PasswordValidator.minLength} caracteres",
              ),
              buildRule(
                PasswordValidator.hasLetter(password),
                "Contiene letras",
              ),
              buildRule(
                PasswordValidator.hasNumber(password),
                "Contiene números",
              ),
              buildRule(
                PasswordValidator.hasSpecial(password),
                "Contiene carácter especial",
              ),
              const SizedBox(height: 16),
              TextField(
                controller: confirmController,
                obscureText: !showConfirmPassword,
                decoration: InputDecoration(
                  labelText: "Confirmar contraseña",
                  suffixIcon: IconButton(
                    icon: Icon(
                      showConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        showConfirmPassword = !showConfirmPassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (resetError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    resetError!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : resetPassword,
                  child: loading
                      ? const CircularProgressIndicator()
                      : const Text("Cambiar contraseña"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
