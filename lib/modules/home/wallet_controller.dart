import 'package:digitalwallet/modules/home/txn_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class WalletController extends GetxController {
  final Box<TxnModel> txBox;
  WalletController({required this.txBox});

  final isLoading = true.obs;
  final txns = <TxnModel>[].obs;

  final prevBalance = 0.0.obs;
  final balance = 0.0.obs;

  final incomeTotal = 0.0.obs;
  final expenseTotal = 0.0.obs;

  final monthlyLimit = 20000.0.obs; // demo

  // chart
  final last7Expense = <double>[].obs; // length 7
  final last7Labels = <String>[].obs; // length 7 (Mon..)

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    isLoading.value = true;

    if (txBox.isEmpty) {
      await _seed();
    } else {
      final list = txBox.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      txns.assignAll(list);
      _recalc();
    }

    isLoading.value = false;
  }

  Future<void> _seed() async {
    final now = DateTime.now();
    final seed = <TxnModel>[
      TxnModel(
        id: 'seed_salary',
        title: 'Salary',
        subtitle: 'ACME Ltd.',
        amount: 25000,
        type: TxnType.income,
        iconCodePoint: Icons.payments_rounded.codePoint,
        // Modern replacement for .value
        colorValue: const Color(0xFF22C55E).toARGB32(),
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      TxnModel(
        id: 'seed_coffee',
        title: 'Coffee',
        subtitle: 'Cafe Bloom',
        amount: 120,
        type: TxnType.expense,
        iconCodePoint: Icons.local_cafe_rounded.codePoint,
        colorValue: const Color(0xFF6366F1).toARGB32(),
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      TxnModel(
        id: 'seed_grocery',
        title: 'Groceries',
        subtitle: 'Daily Mart',
        amount: 980,
        type: TxnType.expense,
        iconCodePoint: Icons.shopping_bag_rounded.codePoint,
        colorValue: const Color(0xFFF97316).toARGB32(),
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      TxnModel(
        id: 'seed_recharge',
        title: 'Mobile Recharge',
        subtitle: 'Prepaid',
        amount: 299,
        type: TxnType.expense,
        iconCodePoint: Icons.phone_android_rounded.codePoint,
        colorValue: const Color(0xFF06B6D4).toARGB32(),
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
    ];

    for (final t in seed) {
      await txBox.put(t.id, t);
    }

    txns.assignAll(seed..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
    _recalc();
  }

  void _recalc() {
    prevBalance.value = balance.value;

    double income = 0;
    double expense = 0;

    for (final t in txns) {
      if (t.type == TxnType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    incomeTotal.value = income;
    expenseTotal.value = expense;
    balance.value = income - expense; // demo logic

    _recalcLast7DaysExpense();
  }

  void _recalcLast7DaysExpense() {
    final now = DateTime.now();
    final fmt = DateFormat('E'); // Mon, Tue...

    final values = <double>[];
    final labels = <String>[];

    // oldest -> newest (6 days ago .. today)
    for (int i = 6; i >= 0; i--) {
      final d = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final start = d;
      final end = d.add(const Duration(days: 1));

      double sum = 0;
      for (final t in txns) {
        if (t.type == TxnType.expense &&
            t.createdAt.isAfter(start) &&
            t.createdAt.isBefore(end)) {
          sum += t.amount;
        }
      }

      values.add(sum);
      labels.add(fmt.format(d));
    }

    last7Expense.assignAll(values);
    last7Labels.assignAll(labels);
  }

  Future<void> addTxn({
    required String title,
    required String subtitle,
    required double amount,
    required TxnType type,
    required IconData icon,
    required Color color,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();

    final txn = TxnModel(
      id: id,
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty ? '—' : subtitle.trim(),
      amount: amount,
      type: type,
      iconCodePoint: icon.codePoint,
      // Fixed: Using toARGB32() instead of .value
      colorValue: color.toARGB32(),
      createdAt: DateTime.now(),
    );

    await txBox.put(id, txn);
    txns.insert(0, txn);
    _recalc();
  }

  Future<void> removeTxn(String id) async {
    await txBox.delete(id);
    txns.removeWhere((e) => e.id == id);
    _recalc();
  }

  Future<void> clearAll() async {
    await txBox.clear();
    txns.clear();
    _recalc();
  }
}
