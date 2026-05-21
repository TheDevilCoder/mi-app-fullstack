// class PasswordValidator {
//   static int minLength = 8;

//   static bool hasMinLength(String value) {
//     return value.length >= minLength;
//   }

//   static bool hasLetter(String value) {
//     return RegExp(r'[A-Za-z]').hasMatch(value);
//   }

//   static bool hasNumber(String value) {
//     return RegExp(r'[0-9]').hasMatch(value);
//   }

//   static bool hasSpecial(String value) {
//     return RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value);
//   }
// }

class PasswordValidator {
  static const int minLength = 8;

  static bool hasMinLength(String value) {
    return value.length >= minLength;
  }

  // Compatibilidad con código viejo
  static bool hasLetter(String value) {
    return RegExp(r'[A-Za-z]').hasMatch(value);
  }

  static bool hasUppercase(String value) {
    return RegExp(r'[A-Z]').hasMatch(value);
  }

  static bool hasLowercase(String value) {
    return RegExp(r'[a-z]').hasMatch(value);
  }

  static bool hasNumber(String value) {
    return RegExp(r'[0-9]').hasMatch(value);
  }

  static bool hasSpecial(String value) {
    return RegExp(
      r'[!@#\$%^&*(),.?":{}|<>]',
    ).hasMatch(value);
  }
}
