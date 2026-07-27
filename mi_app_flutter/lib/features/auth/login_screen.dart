import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import '../../widgets/password_field.dart';
import '../../core/api_exception.dart';

import 'register_screen.dart';
import 'request_reset_screen.dart';
import '../../l10n/app_messages.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  String? loginError;

  @override
  void initState() {
    super.initState();

    emailController.clear();
    passwordController.clear();
    loginError = null;
  }

// Desde aca
  Future<void> login() async {
    print("LOGIN BUTTON");

    if (!formKey.currentState!.validate()) {
      print("FORM INVALID");
      return;
    }

    print("FORM VALID");

    setState(() {
      loading = true;
      loginError = null;
    });

    try {
      print("CALLING AUTH SERVICE");

      await AuthService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      print("AUTH OK");

      if (!mounted) return;

      emailController.clear();
      passwordController.clear();

      print("GOING TO HOME");

      // Navigator.pushReplacementNamed(
      //   context,
      //   "/home",
      // );
      context.go('/home');
      //context.go('/store');

      print("GO CALLED");

      print("NAVIGATION OK");
    } on ApiException catch (e) {
      print("API ERROR => ${e.code} - ${e.message}");

      if (!mounted) return;

      setState(() {
        switch (e.code) {
          case "INVALID_PASSWORD":
          case "USER_NOT_FOUND":
          case "INVALID_CREDENTIALS":
            loginError = AppMessages.get("INVALID_CREDENTIALS");
            break;

          case "INVALID_EMAIL":
            loginError = AppMessages.get("INVALID_EMAIL");
            break;

          case "TOO_MANY_REQUESTS":
            loginError = AppMessages.get("TOO_MANY_REQUESTS");
            break;

          default:
            loginError = e.message.isNotEmpty
                ? e.message
                : AppMessages.get("unexpected_error");
        }
      });
    } catch (e, stackTrace) {
      print("GENERAL ERROR => $e");
      print("STACKTRACE =>");
      print(stackTrace);

      if (!mounted) return;

      setState(() {
        loginError = AppMessages.get(
          "unexpected_error",
        );
      });
    } finally {
      print("LOGIN FINALLY");

      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }
  // // Future<void> login() async {
  // //   print("LOGIN BUTTON");

  // //   if (!formKey.currentState!.validate()) {
  // //     print("FORM INVALID");
  // //     return;
  // //   }

  // //   print("FORM VALID");

  // //   setState(() {
  // //     loading = true;
  // //     loginError = null;
  // //   });

  // //   try {
  // //     print("CALLING AUTH SERVICE");

  // //     await AuthService.login(
  // //       email: emailController.text.trim(),
  // //       password: passwordController.text,
  // //     );

  // //     print("AUTH OK");

  // //     if (!mounted) return;

  // //     emailController.clear();
  // //     passwordController.clear();

  // //     print("GOING TO HOME");

  // //     Navigator.pushReplacementNamed(
  // //       context,
  // //       "/home",
  // //     );

  // //     print("NAVIGATION OK");
  // //   } on ApiException catch (e) {
  // //     print("API ERROR => ${e.code} - ${e.message}");

  // //     if (!mounted) return;

  // //     setState(() {
  // //       switch (e.code) {
  // //         case "INVALID_PASSWORD":
  // //         case "USER_NOT_FOUND":
  // //         case "INVALID_CREDENTIALS":
  // //           loginError = AppMessages.get("INVALID_CREDENTIALS");
  // //           break;

  // //         case "INVALID_EMAIL":
  // //           loginError = AppMessages.get("INVALID_EMAIL");
  // //           break;

  // //         case "TOO_MANY_REQUESTS":
  // //           loginError = AppMessages.get("TOO_MANY_REQUESTS");
  // //           break;

  // //         default:
  // //           loginError = e.message.isNotEmpty
  // //               ? e.message
  // //               : AppMessages.get("unexpected_error");
  // //       }
  // //     });
  // //   } catch (e) {
  // //     print("GENERAL ERROR => $e");

  // //     if (!mounted) return;

  // //     setState(() {
  // //       loginError = AppMessages.get(
  // //         "unexpected_error",
  // //       );
  // //     });
  // //   } finally {
  // //     print("LOGIN FINALLY");

  // //     if (!mounted) return;

  // //     setState(() {
  // //       loading = false;
  // //     });
  // //   }
  // // }
  // Future<void> login() async {
  //   if (!formKey.currentState!.validate()) return;

  //   setState(() {
  //     loading = true;
  //     loginError = null;
  //   });

  //   try {
  //     await AuthService.login(
  //       email: emailController.text.trim(),
  //       password: passwordController.text,
  //     );

  //     if (!mounted) return;

  //     emailController.clear();
  //     passwordController.clear();

  //     Navigator.pushReplacementNamed(
  //       context,
  //       "/home",
  //     );
  //   } on ApiException catch (e) {
  //     if (!mounted) return;

  //     setState(() {
  //       switch (e.code) {
  //         case "INVALID_PASSWORD":
  //         case "USER_NOT_FOUND":
  //         case "INVALID_CREDENTIALS":
  //           loginError = AppMessages.get("INVALID_CREDENTIALS");
  //           break;

  //         case "INVALID_EMAIL":
  //           loginError = AppMessages.get("INVALID_EMAIL");
  //           break;

  //         case "TOO_MANY_REQUESTS":
  //           loginError = AppMessages.get("TOO_MANY_REQUESTS");
  //           break;

  //         default:
  //           loginError = e.message.isNotEmpty
  //               ? e.message
  //               : AppMessages.get(
  //                   "unexpected_error",
  //                 );
  //       }
  //     });
  //   } catch (_) {
  //     if (!mounted) return;

  //     setState(() {
  //       loginError = AppMessages.get(
  //         "unexpected_error",
  //       );
  //     });
  //   } finally {
  //     if (!mounted) return;

  //     setState(() {
  //       loading = false;
  //     });
  //   }
  // }

// hasta aca
  void goToRegister() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RegisterScreen(),
      ),
    );

    if (result == true) {
      emailController.clear();
      passwordController.clear();

      setState(() {
        loginError = null;
      });
    }
  }

  void goToReset() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RequestResetScreen(),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  Text(
                    AppMessages.get(
                      "login",
                    ),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  TextFormField(
                    controller: emailController,
                    validator: Validators.email,
                    decoration: InputDecoration(
                      labelText: AppMessages.get(
                        "email",
                      ),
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
                    validator: Validators.required,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  if (loginError != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: Text(
                        loginError!,
                        style: const TextStyle(
                          color: Colors.red,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : login,
                      child: loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(),
                            )
                          : Text(
                              AppMessages.get(
                                "login",
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  TextButton(
                    onPressed: goToRegister,
                    child: Text(
                      AppMessages.get(
                        "create_account",
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: goToReset,
                    child: Text(
                      AppMessages.get(
                        "forgot_password",
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
