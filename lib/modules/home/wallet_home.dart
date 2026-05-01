import 'package:digitalwallet/modules/home/action_pill.dart';
import 'package:digitalwallet/modules/home/add_txn_sheet.dart';
import 'package:digitalwallet/modules/home/balance_glass_card.dart';
import 'package:digitalwallet/modules/home/blob_background.dart';
import 'package:digitalwallet/modules/home/budget_settings_sheet.dart';
import 'package:digitalwallet/modules/home/lock_settings_sheet.dart';
import 'package:digitalwallet/modules/home/spending_chart.dart';
import 'package:digitalwallet/modules/home/states.dart';
import 'package:digitalwallet/modules/home/theme_controller.dart';
import 'package:digitalwallet/modules/home/txn_details_sheet.dart';
import 'package:digitalwallet/modules/home/txn_model.dart';
import 'package:digitalwallet/modules/home/txn_tile.dart';
import 'package:digitalwallet/modules/home/wallet_categories.dart';
import 'package:digitalwallet/modules/home/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class WalletHome extends StatefulWidget {
  const WalletHome({super.key});

  @override
  State<WalletHome> createState() => _WalletHomeState();
}

class _WalletHomeState extends State<WalletHome> with TickerProviderStateMixin {
  late final AnimationController _bgCtrl;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _searchCtrl.dispose();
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
                        'Filters • grouped history • export • budget',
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
                          value: 'budget',
                          child: Text('Budget Settings'),
                        ),
                        PopupMenuItem(
                          value: 'export',
                          child: Text('Export CSV (Share)'),
                        ),
                        PopupMenuItem(
                          value: 'lock',
                          child: Text('App Lock Settings'),
                        ),
                        PopupMenuItem(
                          value: 'clear',
                          child: Text('Clear all (demo)'),
                        ),
                      ],
                      onSelected: (v) async {
                        if (v == 'clear') {
                          await walletCtrl.clearAll();
                          if (context.mounted) _snack(context, 'Cleared');
                        } else if (v == 'budget') {
                          Get.bottomSheet(
                            const BudgetSettingsSheet(),
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                          );
                        } else if (v == 'lock') {
                          Get.bottomSheet(
                            const LockSettingsSheet(),
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                          );
                        } else if (v == 'export') {
                          final csv = walletCtrl.exportCsv(useFiltered: true);

                          try {
                            await Share.share(
                              csv,
                              subject: 'Digital Wallet Export',
                            );
                          } catch (e) {
                            await Clipboard.setData(ClipboardData(text: csv));
                            if (context.mounted) {
                              _snack(
                                context,
                                'Share not ready. Copied CSV to clipboard.',
                              );
                            }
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

                // Search + Filters
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _searchCtrl,
                          onChanged: walletCtrl.setSearch,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search_rounded),
                            hintText: 'Search title, subtitle, category...',
                          ),
                        ),
                        const SizedBox(height: 10),

                        // All/Expense/Income
                        Obx(() {
                          final f = walletCtrl.selectedType.value;
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ChoiceChip(
                                label: const Text('All'),
                                selected: f == HistoryTypeFilter.all,
                                onSelected: (_) =>
                                    walletCtrl.setType(HistoryTypeFilter.all),
                              ),
                              ChoiceChip(
                                label: const Text('Expense'),
                                selected: f == HistoryTypeFilter.expense,
                                onSelected: (_) => walletCtrl.setType(
                                  HistoryTypeFilter.expense,
                                ),
                              ),
                              ChoiceChip(
                                label: const Text('Income'),
                                selected: f == HistoryTypeFilter.income,
                                onSelected: (_) => walletCtrl.setType(
                                  HistoryTypeFilter.income,
                                ),
                              ),
                            ],
                          );
                        }),

                        const SizedBox(height: 10),

                        // Date filters
                        Obx(() {
                          final df = walletCtrl.dateFilter.value;

                          Widget chip(String t, DateFilter v) => FilterChip(
                            label: Text(t),
                            selected: df == v,
                            onSelected: (_) => walletCtrl.setDateFilter(v),
                          );

                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                chip('All', DateFilter.all),
                                const SizedBox(width: 8),
                                chip('Today', DateFilter.today),
                                const SizedBox(width: 8),
                                chip('7D', DateFilter.last7),
                                const SizedBox(width: 8),
                                chip('30D', DateFilter.last30),
                                const SizedBox(width: 8),
                                FilterChip(
                                  label: const Text('Custom'),
                                  selected: df == DateFilter.custom,
                                  onSelected: (_) async {
                                    final now = DateTime.now();
                                    final range = await showDateRangePicker(
                                      context: context,
                                      firstDate: DateTime(now.year - 2),
                                      lastDate: DateTime(now.year + 2),
                                    );
                                    if (range != null) {
                                      walletCtrl.setCustomRange(range);
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 10),

                        // Category filter (dynamic)
                        Obx(() {
                          final cat = walletCtrl.selectedCategory.value;
                          final type = walletCtrl.selectedType.value;

                          final names = <String>{};
                          if (type == HistoryTypeFilter.income) {
                            names.addAll(incomeCategories.map((e) => e.name));
                          } else if (type == HistoryTypeFilter.expense) {
                            names.addAll(expenseCategories.map((e) => e.name));
                          } else {
                            names.addAll(expenseCategories.map((e) => e.name));
                            names.addAll(incomeCategories.map((e) => e.name));
                          }

                          final list = names.toList()..sort();
                          final allCats = <String>['All', ...list];

                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: allCats.map((c) {
                                final selected = cat == c;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(c),
                                    selected: selected,
                                    onSelected: (_) =>
                                        walletCtrl.setCategory(c),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Quick actions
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

                // History title
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                    child: Row(
                      children: [
                        Text(
                          'History',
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

                // Grouped list
                Obx(() {
                  if (walletCtrl.isLoading.value) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 10, 16, 90),
                        child: LoadingListSkeleton(),
                      ),
                    );
                  }

                  final list = walletCtrl.filteredTxns;

                  if (list.isEmpty) {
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

                  final rows = _buildRows(list);

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final r = rows[index];

                        if (r.header != null) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(2, 10, 2, 8),
                            child: Text(
                              r.header!,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: cs.onSurfaceVariant,
                                  ),
                            ),
                          );
                        }

                        final t = r.txn!;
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
                            child:
                                TxnTile(
                                      txn: t,
                                      onTap: () {
                                        Get.bottomSheet(
                                          TxnDetailsSheet(txn: t),
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                        );
                                      },
                                    )
                                    .animate(key: ValueKey('tile_${t.id}'))
                                    .fadeIn(duration: 260.ms)
                                    .slideX(
                                      begin: 0.04,
                                      curve: Curves.easeOutCubic,
                                    ),
                          ),
                        );
                      }, childCount: rows.length),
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

class _RowItem {
  final String? header;
  final TxnModel? txn;
  const _RowItem.header(this.header) : txn = null;
  const _RowItem.txn(this.txn) : header = null;
}

List<_RowItem> _buildRows(List<TxnModel> txns) {
  final rows = <_RowItem>[];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final fmt = DateFormat('MMM d, yyyy');

  DateTime? lastDay;

  for (final t in txns) {
    final d = DateTime(t.createdAt.year, t.createdAt.month, t.createdAt.day);

    if (lastDay == null || d != lastDay) {
      String title;
      if (d == today) {
        title = 'Today';
      } else if (d == yesterday) {
        title = 'Yesterday';
      } else {
        title = fmt.format(d);
      }
      rows.add(_RowItem.header(title));
      lastDay = d;
    }

    rows.add(_RowItem.txn(t));
  }
  return rows;
}
