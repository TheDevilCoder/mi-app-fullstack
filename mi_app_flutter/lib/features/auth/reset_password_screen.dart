import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/password_validator.dart';
import '../../core/api_exception.dart';
import '../../l10n/app_messages.dart';
import 'package:go_router/go_router.dart';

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

    debugPrint("🟡 RESET SCREEN INIT");
    debugPrint("TOKEN RAW:");
    debugPrint(widget.token);
    debugPrint("TOKEN LENGTH:");
    debugPrint(widget.token.length.toString());

    loadUserInfo();
  }

  Future<void> loadUserInfo() async {
    print("TOKEN FINAL EN SCREEN: ${widget.token}");
    try {
// ======================================================
// Inicio Debugrint
// ======================================================
      debugPrint("=====================");

      debugPrint("RESET SCREEN");

      debugPrint("TOKEN RECIBIDO:");

      debugPrint(
        widget.token,
      );

      debugPrint("TOKEN LENGTH:");

      debugPrint(
        widget.token.length.toString(),
      );

      debugPrint("=====================");

// ======================================================
// Fin Debugrint
// ======================================================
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
        resetError = AppMessages.get(
          "TOKEN_INVALID",
        );
      });

      return;
    }

    final passwordValue = passwordController.text;

    final confirmValue = confirmController.text;

    if (passwordValue != confirmValue) {
      setState(() {
        resetError = AppMessages.get(
          "PASSWORDS_NOT_MATCH",
        );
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
        SnackBar(
          content: Text(
            AppMessages.get(
              "PASSWORD_UPDATED",
            ),
          ),
        ),
      );

      // Navigator.pushReplacementNamed(
      //   context,
      //   "/login",
      // );
      // // context.go('/login');
      GoRouter.of(context).go('/login');
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        switch (e.code) {
          case "TOKEN_EXPIRED":
            resetError = AppMessages.get(
              "TOKEN_EXPIRED",
            );

            break;

          case "TOKEN_INVALID":
            resetError = AppMessages.get(
              "TOKEN_INVALID",
            );

            break;

          case "WEAK_PASSWORD":
            resetError = AppMessages.get(
              "WEAK_PASSWORD",
            );

            break;

          default:
            resetError = e.message.isNotEmpty
                ? e.message
                : AppMessages.get(
                    "RESET_ERROR",
                  );
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        resetError = AppMessages.get(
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

  Widget buildRule(
    bool valid,
    String text,
  ) {
    return Row(
      children: [
        Text(
          valid ? "✔" : "❌",
        ),
        const SizedBox(
          width: 8,
        ),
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
        title: Text(
          AppMessages.get(
            "RESET_PASSWORD",
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(
          16,
        ),
        child: Column(
          children: [
            if (loadingUserInfo)
              const CircularProgressIndicator()
            else if (invalidToken)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(
                    20,
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 50,
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Text(
                        AppMessages.get(
                          "TOKEN_INVALID_EXPIRED",
                        ),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(
                        height: 12,
                      ),
                      Text(
                        AppMessages.get(
                          "INVALID_LINK",
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(
                            context,
                            '/login',
                          );
                        },
                        child: Text(
                          AppMessages.get(
                            "GO_LOGIN",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Text(
                AppMessages.get(
                  "RESET_FOR",
                ),
              ),
              const SizedBox(
                height: 8,
              ),
              Text(
                "$userName - $userEmail",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(
                height: 24,
              ),
              TextField(
                controller: passwordController,
                obscureText: !showPassword,
                onChanged: (value) {
                  setState(() {
                    password = value;
                  });
                },
                decoration: InputDecoration(
                  labelText: AppMessages.get(
                    "NEW_PASSWORD",
                  ),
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
              const SizedBox(
                height: 16,
              ),
              buildRule(
                PasswordValidator.hasMinLength(
                  password,
                ),
                "${AppMessages.get("MINIMUM")} ${PasswordValidator.minLength} ${AppMessages.get("CHARACTERS")}",
              ),
              buildRule(
                PasswordValidator.hasLetter(
                  password,
                ),
                AppMessages.get(
                  "HAS_LETTERS",
                ),
              ),
              buildRule(
                PasswordValidator.hasNumber(
                  password,
                ),
                AppMessages.get(
                  "HAS_NUMBERS",
                ),
              ),
              buildRule(
                PasswordValidator.hasSpecial(
                  password,
                ),
                AppMessages.get(
                  "HAS_SPECIAL",
                ),
              ),
              const SizedBox(
                height: 16,
              ),
              TextField(
                controller: confirmController,
                obscureText: !showConfirmPassword,
                decoration: InputDecoration(
                  labelText: AppMessages.get(
                    "CONFIRM_PASSWORD",
                  ),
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
              const SizedBox(
                height: 16,
              ),
              if (resetError != null)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 10,
                  ),
                  child: Text(
                    resetError!,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ),
              const SizedBox(
                height: 24,
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : resetPassword,
                  child: loading
                      ? const CircularProgressIndicator()
                      : Text(
                          AppMessages.get(
                            "CHANGE_PASSWORD",
                          ),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
