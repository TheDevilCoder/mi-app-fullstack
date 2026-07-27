import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import '../../widgets/password_field.dart';
import '../../core/api_exception.dart';
import '../../l10n/app_messages.dart';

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
    if (!formKey.currentState!.validate()) {
      return;
    }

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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppMessages.get(
              "user_created",
            ),
          ),
        ),
      );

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
            emailError = AppMessages.get(
              "USER_ALREADY_EXISTS",
            );
            break;

          case "INVALID_EMAIL":
            emailError = AppMessages.get(
              "INVALID_EMAIL",
            );
            break;

          case "WEAK_PASSWORD":
            passwordError = AppMessages.get(
              "WEAK_PASSWORD",
            );
            break;

          default:
            registerError = e.message.isNotEmpty
                ? e.message
                : AppMessages.get(
                    "unexpected_error",
                  );
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        registerError = AppMessages.get(
          "unexpected_error",
        );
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
        title: Text(
          AppMessages.get(
            "create_account",
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(
            20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: nameController,
                  validator: Validators.required,
                  decoration: InputDecoration(
                    labelText: AppMessages.get(
                      "name",
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                TextFormField(
                  controller: emailController,
                  validator: Validators.email,
                  decoration: InputDecoration(
                    labelText: AppMessages.get(
                      "email",
                    ),
                    errorText: emailError,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                PasswordField(
                  controller: passwordController,
                  label: AppMessages.get(
                    "password",
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(
                  height: 10,
                ),
                PasswordField(
                  controller: confirmPasswordController,
                  label: AppMessages.get(
                    "repeat_password",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppMessages.get(
                        "repeat_password_required",
                      );
                    }

                    if (value != passwordController.text) {
                      return AppMessages.get(
                        "passwords_not_match",
                      );
                    }

                    return null;
                  },
                ),
                const SizedBox(
                  height: 10,
                ),
                if (passwordError != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: 10,
                    ),
                    child: Text(
                      passwordError!,
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ),
                if (registerError != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: 10,
                    ),
                    child: Text(
                      registerError!,
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  ),
                const SizedBox(
                  height: 20,
                ),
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
                        : Text(
                            AppMessages.get(
                              "create_account",
                            ),
                          ),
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
