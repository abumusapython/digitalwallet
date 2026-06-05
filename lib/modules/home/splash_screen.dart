import 'dart:math';
import 'dart:ui';
import 'package:digitalwallet/modules/home/blob_background.dart';
import 'package:digitalwallet/modules/home/lock_controller.dart';
import 'package:digitalwallet/modules/home/lock_screen.dart';
import 'package:digitalwallet/modules/home/theme_controller.dart';
import 'package:digitalwallet/modules/home/wallet_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide GetNumUtils;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _bgCtrl;
  late final AnimationController _ringCtrl;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    Future.delayed(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      final lockCtrl = Get.find<LockController>();

      if (lockCtrl.enabled.value) {
        Get.off(
          () => const LockScreen(),
          transition: Transition.fade,
          duration: const Duration(milliseconds: 420),
        );
      } else {
        Get.off(
          () => const WalletHome(),
          transition: Transition.fade,
          duration: const Duration(milliseconds: 420),
        );
      }
    });
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _ringCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          Obx(
            () => BlobBackground(
              controller: _bgCtrl,
              isDark: themeCtrl.isDark.value,
            ),
          ),

          // soft overlay
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    cs.surface.withValues(alpha: 0.0),
                    cs.surface.withValues(alpha: 0.30),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Floating logo + rotating ring (WOW)
                    AnimatedBuilder(
                          animation: _ringCtrl,
                          builder: (context, _) {
                            final t = _ringCtrl.value;
                            final floatY = sin(t * 2 * pi) * 8;
                            return Transform.translate(
                              offset: Offset(0, floatY),
                              child: _RingLogo(angle: t * 2 * pi),
                            );
                          },
                        )
                        .animate()
                        .fadeIn(duration: 420.ms)
                        .scale(
                          begin: const Offset(0.90, 0.90),
                          curve: Curves.easeOutBack,
                        ),

                    const SizedBox(height: 18),

                    ShaderMask(
                          shaderCallback: (rect) => LinearGradient(
                            colors: [cs.primary, cs.tertiary],
                          ).createShader(rect),
                          child: Text(
                            'Digital Wallet',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.8,
                                  color: Colors.white,
                                ),
                          ),
                        )
                        .animate()
                        .fadeIn(delay: 120.ms, duration: 500.ms)
                        .slideY(begin: 0.18, curve: Curves.easeOutCubic),

                    const SizedBox(height: 8),

                    Text(
                      'Secure • Fast • Modern',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.onSurfaceVariant,
                      ),
                    ).animate().fadeIn(delay: 220.ms, duration: 450.ms),

                    const SizedBox(height: 20),

                    _MiniPreviewCard()
                        .animate()
                        .fadeIn(delay: 260.ms, duration: 500.ms)
                        .slideY(begin: 0.10, curve: Curves.easeOutCubic),

                    const SizedBox(height: 22),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        _Dot(delayMs: 0),
                        SizedBox(width: 8),
                        _Dot(delayMs: 120),
                        SizedBox(width: 8),
                        _Dot(delayMs: 240),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Powered by MD. ABU MUSA',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ).animate().fadeIn(delay: 320.ms, duration: 450.ms),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingLogo extends StatelessWidget {
  final double angle;
  const _RingLogo({required this.angle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: angle,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    cs.primary.withValues(alpha: 0.10),
                    cs.primary.withValues(alpha: 0.95),
                    cs.tertiary.withValues(alpha: 0.95),
                    cs.primary.withValues(alpha: 0.10),
                  ],
                ),
              ),
            ),
          ),
          ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.surface.withValues(alpha: 0.72),
                  border: Border.all(
                    color: cs.outlineVariant.withValues(alpha: 0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 24,
                      spreadRadius: 1,
                      offset: const Offset(0, 12),
                      color: cs.primary.withValues(alpha: 0.18),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 42,
                  color: cs.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.25),
            ),
            gradient: LinearGradient(
              colors: [
                cs.surface.withValues(alpha: 0.70),
                cs.surface.withValues(alpha: 0.35),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      cs.primary.withValues(alpha: 0.92),
                      cs.tertiary.withValues(alpha: 0.75),
                    ],
                  ),
                ),
                child: const Icon(Icons.lock_rounded, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Budget & Insights',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Track income & expense beautifully',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final int delayMs;
  const _Dot({required this.delayMs});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: 0.9),
            shape: BoxShape.circle,
          ),
        )
        .animate(onPlay: (c) => c.repeat())
        .scale(
          delay: Duration(milliseconds: delayMs),
          duration: 520.ms,
          begin: const Offset(0.65, 0.65),
          end: const Offset(1.05, 1.05),
          curve: Curves.easeInOut,
        )
        .then()
        .scale(
          duration: 520.ms,
          begin: const Offset(1.05, 1.05),
          end: const Offset(0.65, 0.65),
          curve: Curves.easeInOut,
        );
  }
}
