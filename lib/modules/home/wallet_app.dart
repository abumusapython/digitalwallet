import 'package:digitalwallet/modules/home/splash_screen.dart';
import 'package:digitalwallet/modules/home/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:google_fonts/google_fonts.dart';

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  ThemeData _theme(Brightness b) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF635BFF),
        brightness: b,
      ),
    );

    final cs = base.colorScheme;

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme),
      scaffoldBackgroundColor: b == Brightness.dark
          ? const Color(0xFF0B0F17)
          : const Color(0xFFF7F8FC),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: b == Brightness.dark
            ? const Color(0xFF171A22)
            : Colors.white,
        contentTextStyle: TextStyle(
          color: cs.onSurface,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surface.withValues(
          alpha: b == Brightness.dark ? 0.40 : 0.70,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: cs.outlineVariant.withValues(alpha: 0.30),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: cs.primary.withValues(alpha: 0.9),
            width: 1.2,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();

    return Obx(() {
      final isDark = themeCtrl.isDark.value;

      final overlay = isDark
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
            );

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay,
        child: GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Digital Wallet',
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

          // smooth theme transition (old Flutter compatible)
          builder: (context, child) {
            return AnimatedTheme(
              data: Theme.of(context),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: child!,
            );
          },

          home: const SplashScreen(),
        ),
      );
    });
  }
}
