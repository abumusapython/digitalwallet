import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  final GetStorage store;

  ThemeController({required this.store, required bool initialDark}) {
    isDark.value = initialDark;
  }

  final isDark = false.obs;

  void toggle() {
    HapticFeedback.selectionClick();
    isDark.toggle();
    store.write('isDark', isDark.value);
  }
}
