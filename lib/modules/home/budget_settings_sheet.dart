import 'dart:ui';

import 'package:digitalwallet/modules/home/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:intl/intl.dart';

class BudgetSettingsSheet extends StatefulWidget {
  const BudgetSettingsSheet({super.key});

  @override
  State<BudgetSettingsSheet> createState() => _BudgetSettingsSheetState();
}

class _BudgetSettingsSheetState extends State<BudgetSettingsSheet> {
  final _money0 = NumberFormat.currency(symbol: '৳ ', decimalDigits: 0);

  late final TextEditingController _limitCtrl;
  double _limit = 20000;

  @override
  void initState() {
    super.initState();
    final walletCtrl = Get.find<WalletController>();
    _limit = walletCtrl.monthlyLimit.value;
    _limitCtrl = TextEditingController(text: _limit.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _limitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final walletCtrl = Get.find<WalletController>();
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
              child: Column(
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
                        'Budget Settings',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _limit = 20000;
                            _limitCtrl.text = '20000';
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  TextField(
                    controller: _limitCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Monthly limit (৳)',
                    ),
                    onChanged: (v) {
                      final x = double.tryParse(v.trim());
                      if (x != null) setState(() => _limit = x);
                    },
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Text(
                        '৳ 0',
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '৳ 100k',
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _limit.clamp(0, 100000),
                    min: 0,
                    max: 100000,
                    divisions: 100,
                    onChanged: (v) {
                      setState(() {
                        _limit = v;
                        _limitCtrl.text = v.toStringAsFixed(0);
                      });
                    },
                  ),

                  const SizedBox(height: 6),
                  Obx(() {
                    final expense = walletCtrl.expenseTotal.value;
                    final limit = _limit <= 0 ? 1 : _limit;
                    final progress = (expense / limit).clamp(0.0, 1.0);

                    return Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              'Current expense:',
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _money0.format(expense),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: cs.surfaceContainerHighest
                                .withValues(alpha: 0.55),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress >= 0.85 ? cs.error : cs.primary,
                            ),
                          ),
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        walletCtrl.setMonthlyLimit(_limit);
                        Get.back();
                        Get.showSnackbar(
                          GetSnackBar(
                            message:
                                'Monthly limit saved: ${_money0.format(_limit)}',
                            duration: 900.ms,
                            margin: const EdgeInsets.all(16),
                            borderRadius: 16,
                          ),
                        );
                      },
                      icon: const Icon(Icons.save_rounded),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Save'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 220.ms)
        .slideY(begin: 0.12, curve: Curves.easeOutCubic);
  }
}
