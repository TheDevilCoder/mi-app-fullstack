import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import '../../core/api_exception.dart';
import '../../l10n/app_messages.dart';

class RequestResetScreen extends StatefulWidget {
  const RequestResetScreen({
    super.key,
  });

  @override
  State<RequestResetScreen> createState() => _RequestResetScreenState();
}

class _RequestResetScreenState extends State<RequestResetScreen> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();

  bool loading = false;

  String? successMessage;
  String? emailError;
  String? requestError;

  Future<void> sendReset() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      loading = true;

      successMessage = null;
      emailError = null;
      requestError = null;
    });

    try {
      await AuthService.requestPasswordReset(
        email: emailController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        successMessage = AppMessages.get(
          "reset_sent",
        );
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        switch (e.code) {
          case "INVALID_EMAIL":
            emailError = AppMessages.get(
              "INVALID_EMAIL",
            );
            break;

          case "USER_NOT_FOUND":
            requestError = AppMessages.get(
              "USER_NOT_FOUND",
            );

            break;

          case "TOO_MANY_REQUESTS":
            requestError = AppMessages.get(
              "TOO_MANY_REQUESTS",
            );

            break;

          default:
            requestError = e.message.isNotEmpty
                ? e.message
                : AppMessages.get(
                    "request_error",
                  );
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        requestError = AppMessages.get(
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
    emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppMessages.get(
            "recover_password",
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(
          20,
        ),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const SizedBox(
                height: 20,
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
                height: 20,
              ),
              if (successMessage != null)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 10,
                  ),
                  child: Text(
                    successMessage!,
                    style: const TextStyle(
                      color: Colors.green,
                    ),
                  ),
                ),
              if (requestError != null)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 10,
                  ),
                  child: Text(
                    requestError!,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : sendReset,
                  child: loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(),
                        )
                      : Text(
                          AppMessages.get(
                            "send",
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
