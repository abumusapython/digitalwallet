import 'package:digitalwallet/modules/home/txn_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TxnTile extends StatelessWidget {
  final TxnModel txn;
  final VoidCallback? onTap;

  TxnTile({super.key, required this.txn, this.onTap});

  final _money0 = NumberFormat.currency(symbol: '৳ ', decimalDigits: 0);
  final _date = DateFormat('MMM d • h:mm a');

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isIncome = txn.type == TxnType.income;

    final amountColor = isIncome ? const Color(0xFF22C55E) : cs.error;
    final sign = isIncome ? '+' : '-';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: cs.surface.withValues(alpha: 0.72),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: txn.color.withValues(alpha: 0.14),
                ),
                child: Icon(txn.icon, color: txn.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      txn.title,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${txn.category} • ${txn.subtitle} • ${_date.format(txn.createdAt)}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$sign${_money0.format(txn.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: amountColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
