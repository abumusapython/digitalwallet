import 'package:get/get.dart';
import 'package:digitalwallet/modules/home/action_pill.dart';
import 'package:digitalwallet/modules/home/add_txn_sheet.dart';
import 'package:digitalwallet/modules/home/balance_glass_card.dart';
import 'package:digitalwallet/modules/home/blob_background.dart';
import 'package:digitalwallet/modules/home/spending_chart.dart';
import 'package:digitalwallet/modules/home/states.dart';
import 'package:digitalwallet/modules/home/theme_controller.dart';
import 'package:digitalwallet/modules/home/txn_tile.dart';
import 'package:digitalwallet/modules/home/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WalletHome extends StatefulWidget {
  const WalletHome({super.key});

  @override
  State<WalletHome> createState() => _WalletHomeState();
}

class _WalletHomeState extends State<WalletHome> with TickerProviderStateMixin {
  late final AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: GetNumUtils(8).seconds)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();
    final walletCtrl = Get.find<WalletController>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton:
          FloatingActionButton.extended(
                onPressed: _openAddSheet,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add'),
              )
              .animate()
              .fadeIn(duration: 350.ms)
              .slideY(begin: 0.2, curve: Curves.easeOutCubic),

      body: Stack(
        children: [
          Obx(
            () => BlobBackground(
              controller: _bgCtrl,
              isDark: themeCtrl.isDark.value,
            ),
          ),

          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Digital Wallet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Modern GetX UI • local storage • chart',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: 'Toggle theme',
                      onPressed: themeCtrl.toggle,
                      icon: Obx(() {
                        final isDark = themeCtrl.isDark.value;
                        return AnimatedSwitcher(
                          duration: 220.ms,
                          transitionBuilder: (child, anim) =>
                              RotationTransition(
                                turns: Tween<double>(
                                  begin: 0.75,
                                  end: 1,
                                ).animate(anim),
                                child: FadeTransition(
                                  opacity: anim,
                                  child: child,
                                ),
                              ),
                          child: Icon(
                            isDark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            key: ValueKey(isDark),
                          ),
                        );
                      }),
                    ),
                    PopupMenuButton<String>(
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'clear',
                          child: Text('Clear all (demo)'),
                        ),
                      ],
                      onSelected: (v) async {
                        if (v == 'clear') {
                          await walletCtrl.clearAll();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Cleared')),
                            );
                          }
                        }
                      },
                    ),
                    const SizedBox(width: 6),
                  ],
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: const BalanceGlassCard()
                        .animate()
                        .fadeIn(duration: 450.ms)
                        .slideY(begin: 0.08, curve: Curves.easeOutCubic),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                    child: const SpendingChartCard()
                        .animate()
                        .fadeIn(duration: 450.ms)
                        .slideY(begin: 0.06, curve: Curves.easeOutCubic),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Quick actions',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: ActionPill(
                            icon: Icons.send_rounded,
                            label: 'Send',
                            onTap: () => _snack(context, 'Send tapped'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ActionPill(
                            icon: Icons.call_received_rounded,
                            label: 'Request',
                            onTap: () => _snack(context, 'Request tapped'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ActionPill(
                            icon: Icons.qr_code_scanner_rounded,
                            label: 'Scan',
                            onTap: () => _snack(context, 'Scan tapped'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                    child: Row(
                      children: [
                        Text(
                          'Recent transactions',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _openAddSheet,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                  ),
                ),

                Obx(() {
                  if (walletCtrl.isLoading.value) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 10, 16, 90),
                        child: LoadingListSkeleton(),
                      ),
                    );
                  }

                  if (walletCtrl.txns.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 90),
                        child: EmptyState(onAdd: _openAddSheet)
                            .animate()
                            .fadeIn(duration: 350.ms)
                            .scale(begin: const Offset(0.98, 0.98)),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final t = walletCtrl.txns[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: ValueKey(t.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: cs.errorContainer.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              alignment: Alignment.centerRight,
                              child: Icon(
                                Icons.delete_rounded,
                                color: cs.onErrorContainer,
                              ),
                            ),
                            onDismissed: (_) async {
                              await walletCtrl.removeTxn(t.id);
                              if (context.mounted) _snack(context, 'Removed');
                            },
                            child: TxnTile(txn: t)
                                .animate(key: ValueKey('anim_${t.id}'))
                                .fadeIn(duration: 300.ms)
                                .slideX(
                                  begin: 0.06,
                                  curve: Curves.easeOutCubic,
                                ),
                          ),
                        );
                      }, childCount: walletCtrl.txns.length),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static void _openAddSheet() {
    Get.bottomSheet(
      const AddTxnSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), duration: 900.ms));
  }
}
