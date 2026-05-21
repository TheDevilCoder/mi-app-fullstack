import 'password_validator.dart';

class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Campo obligatorio";
    }

    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Ingresá un email";
    }

    final emailRegex = RegExp(
      r'^[^@]+@[^@]+\.[^@]+$',
    );

    if (!emailRegex.hasMatch(value)) {
      return "Email inválido";
    }

    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return "Ingresá una contraseña";
    }

    if (!PasswordValidator.hasMinLength(value)) {
      return "Mínimo 8 caracteres";
    }

    if (!PasswordValidator.hasUppercase(value)) {
      return "Falta mayúscula";
    }

    if (!PasswordValidator.hasLowercase(value)) {
      return "Falta minúscula";
    }

    if (!PasswordValidator.hasNumber(value)) {
      return "Falta número";
    }

    if (!PasswordValidator.hasSpecial(value)) {
      return "Falta carácter especial";
    }

    return null;
  }
}
