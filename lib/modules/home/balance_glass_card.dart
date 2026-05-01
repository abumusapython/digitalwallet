import 'dart:ui';

import 'package:digitalwallet/modules/home/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:intl/intl.dart';

class BalanceGlassCard extends StatefulWidget {
  const BalanceGlassCard({super.key});

  @override
  State<BalanceGlassCard> createState() => _BalanceGlassCardState();
}

class _BalanceGlassCardState extends State<BalanceGlassCard> {
  bool _expanded = false;

  final _money = NumberFormat.currency(symbol: '৳ ', decimalDigits: 2);
  final _money0 = NumberFormat.currency(symbol: '৳ ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final walletCtrl = Get.find<WalletController>();
    final cs = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.28),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cs.surface.withValues(alpha: 0.65),
                cs.surface.withValues(alpha: 0.30),
              ],
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: 22,
                spreadRadius: 1,
                offset: const Offset(0, 16),
                color: Colors.black.withValues(alpha: 0.10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -44,
                top: -44,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        cs.primary.withValues(alpha: 0.28),
                        cs.tertiary.withValues(alpha: 0.10),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedSize(
                duration: 240.ms,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: cs.primary.withValues(alpha: 0.10),
                            border: Border.all(
                              color: cs.primary.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Text(
                            'VISA • Active',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            setState(() => _expanded = !_expanded);
                          },
                          icon: AnimatedRotation(
                            duration: 220.ms,
                            turns: _expanded ? 0.5 : 0,
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                            ),
                          ),
                        ),
                      ],
                    ),

                    Text(
                      'Available balance',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),

                    Obx(() {
                      final from = walletCtrl.prevBalance.value;
                      final to = walletCtrl.balance.value;

                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: from, end: to),
                        duration: 700.ms,
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) {
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _money.format(v),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.6,
                                  ),
                            ),
                          );
                        },
                      );
                    }),

                    const SizedBox(height: 12),

                    Obx(() {
                      final income = walletCtrl.incomeTotal.value;
                      final expense = walletCtrl.expenseTotal.value;
                      final limit = walletCtrl.monthlyLimit.value;

                      final safeLimit = limit <= 0 ? 1.0 : limit;
                      final progress = (expense / safeLimit).clamp(0.0, 1.0);
                      final over = expense > limit && limit > 0;

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (over)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                // ignore: deprecated_member_use
                                color: cs.errorContainer.withValues(
                                  alpha: 0.70,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: cs.error.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning_rounded,
                                    color: cs.onErrorContainer,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Budget exceeded!',
                                      style: TextStyle(
                                        color: cs.onErrorContainer,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().shake(
                              duration: 420.ms,
                              hz: 3,
                              offset: const Offset(2, 0),
                            ),

                          if (over) const SizedBox(height: 10),

                          Row(
                            children: [
                              Expanded(
                                child: _MiniStat(
                                  label: 'Income',
                                  value: _money0.format(income),
                                  color: const Color(0xFF22C55E),
                                  icon: Icons.arrow_downward_rounded,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _MiniStat(
                                  label: 'Expense',
                                  value: _money0.format(expense),
                                  color: cs.error,
                                  icon: Icons.arrow_upward_rounded,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          //  Monthly limit ALWAYS visible
                          Row(
                            children: [
                              Text(
                                'Monthly limit',
                                style: TextStyle(
                                  color: cs.onSurfaceVariant,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _money0.format(limit),
                                style: TextStyle(
                                  color: cs.onSurface,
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

                          AnimatedSwitcher(
                            duration: 220.ms,
                            transitionBuilder: (child, anim) => SizeTransition(
                              sizeFactor: anim,
                              axisAlignment: -1,
                              child: FadeTransition(
                                opacity: anim,
                                child: child,
                              ),
                            ),
                            child: _expanded
                                ? Padding(
                                    key: const ValueKey('expanded_note'),
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Text(
                                      'Tip: Change limit from menu → Budget Settings',
                                      style: TextStyle(
                                        color: cs.onSurfaceVariant,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                : const SizedBox(
                                    key: ValueKey('collapsed_note'),
                                  ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().shimmer(
      duration: 1400.ms,
      delay: 600.ms,
      color: cs.primary.withValues(alpha: 0.06),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
