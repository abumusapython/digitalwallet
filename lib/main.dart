import 'package:digitalwallet/modules/home/lock_controller.dart';
import 'package:digitalwallet/modules/home/wallet_app.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'modules/home/theme_controller.dart';
import 'modules/home/wallet_controller.dart';
import 'modules/home/txn_adapter.dart';
import 'modules/home/txn_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(TxnAdapter().typeId)) {
    Hive.registerAdapter(TxnAdapter());
  }

  final txBox = await Hive.openBox<TxnModel>('txns');

  final store = GetStorage();
  final initialDark = (store.read('isDark') as bool?) ?? false;

  Get.put(
    ThemeController(store: store, initialDark: initialDark),
    permanent: true,
  );
  Get.put(WalletController(txBox: txBox), permanent: true);

  Get.put(LockController(store: store), permanent: true);

  runApp(const WalletApp());
}
