import 'package:flutter/foundation.dart';

class AppEvents {
  static final ValueNotifier<int> packChangeNotifier = ValueNotifier<int>(0);

  static void notifyPackChange() {
    packChangeNotifier.value++;
  }
}
