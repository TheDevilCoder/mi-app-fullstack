import 'dart:ui';

import 'messages_es_ar.dart';
import 'messages_pt_br.dart';
import 'messages_en_us.dart';
import 'messages_de_de.dart';

class AppMessages {
  //static String currentLanguage = "pt_BR";
  static String currentLanguage = detectLanguage();

  static String detectLanguage() {
    final locale = PlatformDispatcher.instance.locale;

    final language = locale.languageCode;
    final country = locale.countryCode;

    final code = "${language}_${country}";

    print("IDIOMA DETECTADO: $code");

    switch (language) {
      case "pt":
        return "pt_BR";

      case "en":
        return "en_US";

      case "de":
        return "de_DE";

      case "es":
        return "es_AR";

      default:
        return "en_US";
    }
  }

  static String get(String code) {
    Map<String, String> dict;

    switch (currentLanguage) {
      case "pt_BR":
        dict = ptBR;
        break;

      case "en_US":
        dict = enUS;
        break;

      case "de_DE":
        dict = deDE;
        break;

      default:
        dict = esAR;
    }

    return dict[code] ?? code;
  }
}
