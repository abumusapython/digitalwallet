import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'txn_model.dart';

enum HistoryTypeFilter { all, expense, income }

enum DateFilter { all, today, last7, last30, custom }

class WalletController extends GetxController {
  final Box<TxnModel> txBox;
  WalletController({required this.txBox});

  final _store = GetStorage();

  final isLoading = true.obs;
  final txns = <TxnModel>[].obs;

  // totals
  final prevBalance = 0.0.obs;
  final balance = 0.0.obs;
  final incomeTotal = 0.0.obs;
  final expenseTotal = 0.0.obs;

  //  budget (persisted)
  final monthlyLimit = 20000.0.obs;

  // filters
  final selectedType = HistoryTypeFilter.all.obs;
  final selectedCategory = 'All'.obs;
  final dateFilter = DateFilter.all.obs;
  final customRange = Rxn<DateTimeRange>();
  final searchQuery = ''.obs;

  // chart
  final last7Expense = <double>[].obs;
  final last7Income = <double>[].obs;
  final last7Labels = <String>[].obs;

  @override
  void onInit() {
    super.onInit();

    //  load monthly limit
    final saved = _store.read('monthly_limit');
    if (saved is num) {
      monthlyLimit.value = saved.toDouble();
    }

    _load();
  }

  // ----- Budget API -----
  void setMonthlyLimit(double v) {
    final value = v.clamp(0, 100000000).toDouble();
    monthlyLimit.value = value;
    _store.write('monthly_limit', value);
  }

  // ----- Filter API -----
  void setType(HistoryTypeFilter v) {
    selectedType.value = v;
    selectedCategory.value = 'All';
  }

  void setCategory(String v) => selectedCategory.value = v;
  void setSearch(String v) => searchQuery.value = v;

  void setDateFilter(DateFilter v) {
    dateFilter.value = v;
    if (v != DateFilter.custom) customRange.value = null;
  }

  void setCustomRange(DateTimeRange range) {
    dateFilter.value = DateFilter.custom;
    customRange.value = range;
  }

  String get chartTitle {
    final t = selectedType.value;
    if (t == HistoryTypeFilter.income) return 'Income (Last 7 days)';
    return 'Spending (Last 7 days)';
  }

  List<double> get chartValues {
    final t = selectedType.value;
    if (t == HistoryTypeFilter.income) return last7Income;
    return last7Expense; // all/expense -> expense
  }

  List<TxnModel> get filteredTxns {
    final q = searchQuery.value.trim().toLowerCase();
    final type = selectedType.value;
    final cat = selectedCategory.value;
    final df = dateFilter.value;
    final range = customRange.value;

    Iterable<TxnModel> list = txns;

    // type filter
    if (type == HistoryTypeFilter.expense) {
      list = list.where((e) => e.type == TxnType.expense);
    } else if (type == HistoryTypeFilter.income) {
      list = list.where((e) => e.type == TxnType.income);
    }

    // category filter
    if (cat != 'All') {
      list = list.where((e) => e.category == cat);
    }

    // date filter
    if (df != DateFilter.all) {
      final now = DateTime.now();
      DateTime start;
      DateTime end;

      if (df == DateFilter.today) {
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
      } else if (df == DateFilter.last7) {
        end = now;
        start = now.subtract(const Duration(days: 7));
      } else if (df == DateFilter.last30) {
        end = now;
        start = now.subtract(const Duration(days: 30));
      } else {
        if (range != null) {
          start = DateTime(
            range.start.year,
            range.start.month,
            range.start.day,
          );
          end = DateTime(
            range.end.year,
            range.end.month,
            range.end.day,
          ).add(const Duration(days: 1));
        } else {
          start = DateTime(1970);
          end = DateTime(2100);
        }
      }

      list = list.where(
        (e) => e.createdAt.isAfter(start) && e.createdAt.isBefore(end),
      );
    }

    // search filter
    if (q.isNotEmpty) {
      list = list.where((e) {
        final s = '${e.title} ${e.subtitle} ${e.category}'.toLowerCase();
        return s.contains(q);
      });
    }

    return list.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // ----- CRUD -----
  Future<void> addTxn({
    required String title,
    required String subtitle,
    required String category,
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
      category: category,
      amount: amount,
      type: type,
      iconCodePoint: icon.codePoint,
      colorValue: color.toARGB32(),
      createdAt: DateTime.now(),
    );

    await txBox.put(id, txn);
    txns.insert(0, txn);
    _recalc();
  }

  Future<void> updateTxn({
    required String id,
    required String title,
    required String subtitle,
    required String category,
    required double amount,
    required TxnType type,
    required IconData icon,
    required Color color,
  }) async {
    final index = txns.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final old = txns[index];

    final updated = TxnModel(
      id: old.id,
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty ? '—' : subtitle.trim(),
      category: category,
      amount: amount,
      type: type,
      iconCodePoint: icon.codePoint,
      colorValue: color.toARGB32(),
      createdAt: old.createdAt,
    );

    await txBox.put(id, updated);
    txns[index] = updated;
    txns.refresh();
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

  // ----- Export -----
  String exportCsv({bool useFiltered = true}) {
    final list = useFiltered ? filteredTxns : txns.toList();
    final df = DateFormat('yyyy-MM-dd HH:mm');

    final sb = StringBuffer();
    sb.writeln('id,date,type,category,title,subtitle,amount');

    for (final t in list) {
      final type = t.type == TxnType.income ? 'income' : 'expense';
      sb.writeln(
        [
          t.id,
          df.format(t.createdAt),
          type,
          _escape(t.category),
          _escape(t.title),
          _escape(t.subtitle),
          t.amount.toStringAsFixed(2),
        ].join(','),
      );
    }
    return sb.toString();
  }

  String _escape(String s) {
    final v = s.replaceAll('"', '""');
    if (v.contains(',') || v.contains('\n')) return '"$v"';
    return v;
  }

  // ----- Internal -----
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
        category: 'Salary',
        amount: 25000,
        type: TxnType.income,
        iconCodePoint: Icons.payments_rounded.codePoint,
        colorValue: const Color(0xFF22C55E).toARGB32(),
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      TxnModel(
        id: 'seed_coffee',
        title: 'Coffee',
        subtitle: 'Cafe Bloom',
        category: 'Food',
        amount: 120,
        type: TxnType.expense,
        iconCodePoint: Icons.local_cafe_rounded.codePoint,
        colorValue: const Color(0xFF6366F1).toARGB32(),
        createdAt: now.subtract(const Duration(minutes: 25)),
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
    balance.value = income - expense;

    _recalcLast7Days();
  }

  void _recalcLast7Days() {
    final now = DateTime.now();
    final fmt = DateFormat('E');

    final exp = <double>[];
    final inc = <double>[];
    final labels = <String>[];

    for (int i = 6; i >= 0; i--) {
      final d = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final start = d;
      final end = d.add(const Duration(days: 1));

      double eSum = 0;
      double iSum = 0;

      for (final t in txns) {
        if (t.createdAt.isAfter(start) && t.createdAt.isBefore(end)) {
          if (t.type == TxnType.expense) eSum += t.amount;
          if (t.type == TxnType.income) iSum += t.amount;
        }
      }

      exp.add(eSum);
      inc.add(iSum);
      labels.add(fmt.format(d));
    }

    last7Expense.assignAll(exp);
    last7Income.assignAll(inc);
    last7Labels.assignAll(labels);
  }
}
