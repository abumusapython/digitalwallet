import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LockController extends GetxController {
  final GetStorage store;
  LockController({required this.store});

  final enabled = false.obs;

  @override
  void onInit() {
    super.onInit();
    enabled.value = (store.read('lock_enabled') as bool?) ?? false;
  }

  bool get hasPin => (store.read('lock_pin') as String?)?.isNotEmpty == true;

  Future<void> enableWithPin(String pin) async {
    store.write('lock_pin', pin);
    store.write('lock_enabled', true);
    enabled.value = true;
  }

  Future<void> disable() async {
    store.write('lock_enabled', false);
    enabled.value = false;
  }

  bool verify(String pin) {
    final saved = (store.read('lock_pin') as String?) ?? '';
    return saved == pin;
  }
}
