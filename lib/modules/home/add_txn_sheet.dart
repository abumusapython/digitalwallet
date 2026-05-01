import 'package:get/get.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'dart:ui';
import 'package:digitalwallet/modules/home/txn_model.dart';
import 'package:digitalwallet/modules/home/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AddTxnSheet extends StatefulWidget {
  const AddTxnSheet({super.key});

  @override
  State<AddTxnSheet> createState() => _AddTxnSheetState();
}

class _AddTxnSheetState extends State<AddTxnSheet> {
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _subtitle = TextEditingController();
  final _amount = TextEditingController();

  TxnType _type = TxnType.expense;
  late WalletCategory _category;

  final _categories = <WalletCategory>[
    WalletCategory('Food', Icons.restaurant_rounded, const Color(0xFFF97316)),
    WalletCategory(
      'Shopping',
      Icons.shopping_bag_rounded,
      const Color(0xFF6366F1),
    ),
    WalletCategory(
      'Bills',
      Icons.receipt_long_rounded,
      const Color(0xFF06B6D4),
    ),
    WalletCategory('Transfer', Icons.send_rounded, const Color(0xFFA855F7)),
    WalletCategory('Salary', Icons.payments_rounded, const Color(0xFF22C55E)),
  ];

  @override
  void initState() {
    super.initState();
    _category = _categories.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final walletCtrl = Get.find<WalletController>();
    final cs = Theme.of(context).colorScheme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                decoration: BoxDecoration(
                  color: cs.surface.withValues(alpha: 0.78),
                  border: Border(
                    top: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.30),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Form(
                    key: _formKey,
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
                              'Add transaction',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const Spacer(),
                            _TypeChips(
                              value: _type,
                              onChanged: (v) => setState(() => _type = v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<WalletCategory>(
                          initialValue: _category,
                          items: _categories
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Row(
                                    children: [
                                      Icon(c.icon, size: 18, color: c.color),
                                      const SizedBox(width: 10),
                                      Text(
                                        c.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _category = v!),
                          decoration: const InputDecoration(
                            labelText: 'Category',
                          ),
                        ),
                        const SizedBox(height: 10),

                        TextFormField(
                          controller: _title,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            hintText: 'Coffee / Salary / Shopping',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Title required'
                              : null,
                        ),
                        const SizedBox(height: 10),

                        TextFormField(
                          controller: _subtitle,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Subtitle (optional)',
                            hintText: 'Merchant / Note',
                          ),
                        ),
                        const SizedBox(height: 10),

                        TextFormField(
                          controller: _amount,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Amount (৳)',
                            hintText: 'e.g. 250',
                          ),
                          validator: (v) {
                            final x = double.tryParse((v ?? '').trim());
                            if (x == null || x <= 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () async {
                              if (!_formKey.currentState!.validate()) return;

                              HapticFeedback.mediumImpact();

                              await walletCtrl.addTxn(
                                title: _title.text,
                                subtitle: _subtitle.text,
                                amount: double.parse(_amount.text.trim()),
                                type: _type,
                                icon: _category.icon,
                                color: _category.color,
                              );

                              Get.back();
                              Get.showSnackbar(
                                GetSnackBar(
                                  message: 'Added successfully',
                                  duration: 900.ms,
                                  snackPosition: SnackPosition.BOTTOM,
                                  margin: const EdgeInsets.all(16),
                                  borderRadius: 16,
                                ),
                              );
                            },
                            icon: const Icon(Icons.check_rounded),
                            label: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('Add'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 220.ms)
        .slideY(begin: 0.12, curve: Curves.easeOutCubic);
  }
}

class _TypeChips extends StatelessWidget {
  final TxnType value;
  final ValueChanged<TxnType> onChanged;

  const _TypeChips({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Expense'),
          selected: value == TxnType.expense,
          onSelected: (_) => onChanged(TxnType.expense),
          selectedColor: cs.errorContainer.withValues(alpha: 0.7),
          labelStyle: TextStyle(
            fontWeight: FontWeight.w900,
            color: cs.onSurface,
          ),
        ),
        ChoiceChip(
          label: const Text('Income'),
          selected: value == TxnType.income,
          onSelected: (_) => onChanged(TxnType.income),
          selectedColor: const Color(0xFF22C55E).withValues(alpha: 0.22),
          labelStyle: TextStyle(
            fontWeight: FontWeight.w900,
            color: cs.onSurface,
          ),
        ),
      ],
    );
  }
}

class WalletCategory {
  final String name;
  final IconData icon;
  final Color color;
  const WalletCategory(this.name, this.icon, this.color);
}
