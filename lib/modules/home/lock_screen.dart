import 'dart:ui';
import 'package:digitalwallet/modules/home/lock_controller.dart';
import 'package:digitalwallet/modules/home/wallet_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide GetNumUtils;

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final entered = ''.obs;
  final wrong = false.obs;

  void _tap(String v) {
    if (entered.value.length >= 4) return;
    entered.value += v;

    if (entered.value.length == 4) {
      final lockCtrl = Get.find<LockController>();
      final ok = lockCtrl.verify(entered.value);

      if (ok) {
        Get.offAll(
          () => const WalletHome(),
          transition: Transition.fade,
          duration: const Duration(milliseconds: 350),
        );
      } else {
        wrong.value = true;
        Future.delayed(const Duration(milliseconds: 450), () {
          wrong.value = false;
          entered.value = '';
        });
      }
    }
  }

  void _backspace() {
    if (entered.value.isEmpty) return;
    entered.value = entered.value.substring(0, entered.value.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  cs.primary.withValues(alpha: 0.18),
                  cs.tertiary.withValues(alpha: 0.10),
                  cs.surface.withValues(alpha: 0.0),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child:
                  ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: Container(
                            width: 360,
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                            decoration: BoxDecoration(
                              color: cs.surface.withValues(alpha: 0.70),
                              border: Border.all(
                                color: cs.outlineVariant.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lock_rounded,
                                  color: cs.primary,
                                  size: 34,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'App Locked',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Enter 4-digit PIN',
                                  style: TextStyle(
                                    color: cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 14),

                                Obx(() {
                                  final n = entered.value.length;
                                  final isWrong = wrong.value;

                                  final dots = Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(4, (i) {
                                      final filled = i < n;
                                      return Container(
                                        width: 14,
                                        height: 14,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: filled
                                              ? (isWrong
                                                    ? cs.error
                                                    : cs.primary)
                                              : cs.outlineVariant.withValues(
                                                  alpha: 0.35,
                                                ),
                                        ),
                                      );
                                    }),
                                  );

                                  return isWrong
                                      ? dots.animate().shake(
                                          duration: 420.ms,
                                          hz: 3,
                                          offset: const Offset(6, 0),
                                        )
                                      : dots;
                                }),

                                const SizedBox(height: 16),
                                _Keypad(onTap: _tap, onBackspace: _backspace),
                              ],
                            ),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 350.ms)
                      .scale(begin: const Offset(0.97, 0.97)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final void Function(String) onTap;
  final VoidCallback onBackspace;

  const _Keypad({required this.onTap, required this.onBackspace});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget key(String t, {VoidCallback? onPressed}) {
      return SizedBox(
        height: 54,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.35)),
          ),
          onPressed: onPressed ?? () => onTap(t),
          child: Text(
            t,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: key('1')),
            const SizedBox(width: 10),
            Expanded(child: key('2')),
            const SizedBox(width: 10),
            Expanded(child: key('3')),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: key('4')),
            const SizedBox(width: 10),
            Expanded(child: key('5')),
            const SizedBox(width: 10),
            Expanded(child: key('6')),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: key('7')),
            const SizedBox(width: 10),
            Expanded(child: key('8')),
            const SizedBox(width: 10),
            Expanded(child: key('9')),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: key('•', onPressed: () {})), // dummy
            const SizedBox(width: 10),
            Expanded(child: key('0')),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 54,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    side: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                  onPressed: onBackspace,
                  child: const Icon(Icons.backspace_rounded),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
