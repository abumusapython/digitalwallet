import 'dart:ui';

import 'package:digitalwallet/modules/home/wallet_categories.dart';
import 'package:digitalwallet/modules/home/wallet_controller.dart';
import 'package:digitalwallet/modules/home/txn_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide GetNumUtils;

class AddTxnSheet extends StatefulWidget {
  final TxnModel? existing; // edit mode
  const AddTxnSheet({super.key, this.existing});

  @override
  State<AddTxnSheet> createState() => _AddTxnSheetState();
}

class _AddTxnSheetState extends State<AddTxnSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  late final TextEditingController _amount;

  late TxnType _type;
  late WalletCategory _category;

  bool get _isEdit => widget.existing != null;

  List<WalletCategory> get _currentCategories => categoriesForTxnType(_type);

  @override
  void initState() {
    super.initState();

    final ex = widget.existing;

    _title = TextEditingController(text: ex?.title ?? '');
    _subtitle = TextEditingController(
      text: (ex?.subtitle == '—') ? '' : (ex?.subtitle ?? ''),
    );
    _amount = TextEditingController(
      text: ex != null ? ex.amount.toStringAsFixed(0) : '',
    );

    _type = ex?.type ?? TxnType.expense;

    // pick category from correct list, fallback to first
    final list = categoriesForTxnType(_type);
    _category = list.firstWhere(
      (c) => c.name == (ex?.category ?? 'General'),
      orElse: () => list.first,
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _setType(TxnType t) {
    if (_type == t) return;

    setState(() {
      _type = t;

      // if previous category not available in new type list, reset
      final list = _currentCategories;
      final stillExists = list.any((c) => c.name == _category.name);
      if (!stillExists) {
        _category = list.first;
      }
    });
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
                              _isEdit ? 'Edit transaction' : 'Add transaction',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const Spacer(),
                            Wrap(
                              spacing: 8,
                              children: [
                                ChoiceChip(
                                  label: const Text('Expense'),
                                  selected: _type == TxnType.expense,
                                  onSelected: (_) => _setType(TxnType.expense),
                                ),
                                ChoiceChip(
                                  label: const Text('Income'),
                                  selected: _type == TxnType.income,
                                  onSelected: (_) => _setType(TxnType.income),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<WalletCategory>(
                          initialValue: _category,
                          items: _currentCategories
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
                          decoration: InputDecoration(
                            labelText: _type == TxnType.income
                                ? 'Income category'
                                : 'Expense category',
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

                              final amount = double.parse(_amount.text.trim());

                              if (_isEdit) {
                                await walletCtrl.updateTxn(
                                  id: widget.existing!.id,
                                  title: _title.text,
                                  subtitle: _subtitle.text,
                                  category: _category.name,
                                  amount: amount,
                                  type: _type,
                                  icon: _category.icon,
                                  color: _category.color,
                                );
                              } else {
                                await walletCtrl.addTxn(
                                  title: _title.text,
                                  subtitle: _subtitle.text,
                                  category: _category.name,
                                  amount: amount,
                                  type: _type,
                                  icon: _category.icon,
                                  color: _category.color,
                                );
                              }

                              Get.back();
                              Get.showSnackbar(
                                GetSnackBar(
                                  message: _isEdit ? 'Updated' : 'Added',
                                  duration: 900.ms,
                                  snackPosition: SnackPosition.BOTTOM,
                                  margin: const EdgeInsets.all(16),
                                  borderRadius: 16,
                                ),
                              );
                            },
                            icon: Icon(
                              _isEdit
                                  ? Icons.save_rounded
                                  : Icons.check_rounded,
                            ),
                            label: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(_isEdit ? 'Save' : 'Add'),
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
