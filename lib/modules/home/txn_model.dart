import 'package:flutter/material.dart';

enum TxnType { income, expense }

class TxnModel {
  final String id;
  final String title;
  final String subtitle;
  final String category; //
  final double amount;
  final TxnType type;

  final int iconCodePoint;
  final int colorValue;

  final DateTime createdAt;

  TxnModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.amount,
    required this.type,
    required this.iconCodePoint,
    required this.colorValue,
    required this.createdAt,
  });

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');
  Color get color => Color(colorValue);
}
