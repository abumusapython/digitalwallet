import 'dart:ui';
import 'package:digitalwallet/modules/home/lock_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide GetNumUtils;

class LockSettingsSheet extends StatefulWidget {
  const LockSettingsSheet({super.key});

  @override
  State<LockSettingsSheet> createState() => _LockSettingsSheetState();
}

class _LockSettingsSheetState extends State<LockSettingsSheet> {
  final pin1 = TextEditingController();
  final pin2 = TextEditingController();

  @override
  void dispose() {
    pin1.dispose();
    pin2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lockCtrl = Get.find<LockController>();
    final cs = Theme.of(context).colorScheme;

    return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                color: cs.surface.withValues(alpha: 0.85),
                border: Border(
                  top: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.30),
                  ),
                ),
              ),
              child: Obx(() {
                final enabled = lockCtrl.enabled.value;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'App Lock',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const Spacer(),
                        Switch(
                          value: enabled,
                          onChanged: (v) async {
                            if (!v) {
                              await lockCtrl.disable();
                            } else {
                              // enable => need pin
                              if (!lockCtrl.hasPin) {
                                // keep off until pin set
                                await lockCtrl.disable();
                                Get.showSnackbar(
                                  GetSnackBar(
                                    message: 'Set PIN first',
                                    duration: 900.ms,
                                    margin: const EdgeInsets.all(16),
                                    borderRadius: 16,
                                  ),
                                );
                              } else {
                                lockCtrl.enabled.value = true;
                                lockCtrl.store.write('lock_enabled', true);
                              }
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: pin1,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'New PIN (4 digits)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: pin2,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm PIN',
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          final a = pin1.text.trim();
                          final b = pin2.text.trim();

                          if (a.length != 4 || b.length != 4) {
                            Get.showSnackbar(
                              GetSnackBar(
                                message: 'PIN must be 4 digits',
                                duration: 900.ms,
                                margin: const EdgeInsets.all(16),
                                borderRadius: 16,
                              ),
                            );
                            return;
                          }
                          if (a != b) {
                            Get.showSnackbar(
                              GetSnackBar(
                                message: 'PIN not matched',
                                duration: 900.ms,
                                margin: const EdgeInsets.all(16),
                                borderRadius: 16,
                              ),
                            );
                            return;
                          }

                          await lockCtrl.enableWithPin(a);
                          pin1.clear();
                          pin2.clear();
                          Get.back();

                          Get.showSnackbar(
                            GetSnackBar(
                              message: 'App lock enabled',
                              duration: 900.ms,
                              margin: const EdgeInsets.all(16),
                              borderRadius: 16,
                            ),
                          );
                        },
                        icon: const Icon(Icons.lock_rounded),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('Set / Change PIN'),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 220.ms)
        .slideY(begin: 0.12, curve: Curves.easeOutCubic);
  }
}
