import 'package:flutter/material.dart';
import 'txn_model.dart';

class WalletCategory {
  final String name;
  final IconData icon;
  final Color color;

  const WalletCategory(this.name, this.icon, this.color);
}

//  Expense categories
const expenseCategories = <WalletCategory>[
  WalletCategory('Food', Icons.restaurant_rounded, Color(0xFFF97316)),
  WalletCategory('Shopping', Icons.shopping_bag_rounded, Color(0xFF6366F1)),
  WalletCategory('Bills', Icons.receipt_long_rounded, Color(0xFF06B6D4)),
  WalletCategory('Transport', Icons.directions_bus_rounded, Color(0xFF0EA5E9)),
  WalletCategory('Transfer', Icons.send_rounded, Color(0xFFA855F7)),
  WalletCategory('General', Icons.category_rounded, Color(0xFF64748B)),
];

//  Income categories
const incomeCategories = <WalletCategory>[
  WalletCategory('Salary', Icons.payments_rounded, Color(0xFF22C55E)),
  WalletCategory('Bonus', Icons.workspace_premium_rounded, Color(0xFF10B981)),
  WalletCategory('Refund', Icons.undo_rounded, Color(0xFF14B8A6)),
  WalletCategory('Investment', Icons.trending_up_rounded, Color(0xFF84CC16)),
  WalletCategory('Gift', Icons.card_giftcard_rounded, Color(0xFFF43F5E)),
  WalletCategory('General', Icons.category_rounded, Color(0xFF64748B)),
];

List<WalletCategory> categoriesForTxnType(TxnType type) {
  return type == TxnType.income ? incomeCategories : expenseCategories;
}
