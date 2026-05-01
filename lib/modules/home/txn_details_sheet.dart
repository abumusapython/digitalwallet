import 'dart:ui';

import 'package:digitalwallet/modules/home/add_txn_sheet.dart';
import 'package:digitalwallet/modules/home/wallet_controller.dart';
import 'package:digitalwallet/modules/home/txn_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart' hide GetNumUtils;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class TxnDetailsSheet extends StatelessWidget {
  final TxnModel txn;
  TxnDetailsSheet({super.key, required this.txn});

  final _money0 = NumberFormat.currency(symbol: '৳ ', decimalDigits: 0);
  final _dt = DateFormat('MMM d, yyyy • h:mm a');

  @override
  Widget build(BuildContext context) {
    final walletCtrl = Get.find<WalletController>();
    final cs = Theme.of(context).colorScheme;

    final isIncome = txn.type == TxnType.income;
    final amountColor = isIncome ? const Color(0xFF22C55E) : cs.error;

    return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              decoration: BoxDecoration(
                color: cs.surface.withValues(alpha: 0.85),
                border: Border(
                  top: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.30),
                  ),
                ),
              ),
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
                      Container(
                        width: 46,
                        height: 46,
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
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${txn.category} • ${_dt.format(txn.createdAt)}',
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${isIncome ? '+' : '-'}${_money0.format(txn.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: amountColor,
                        ),
                      ),
                    ],
                  ),

                  if (txn.subtitle.trim().isNotEmpty &&
                      txn.subtitle != '—') ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        txn.subtitle,
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Get.back();
                            Get.bottomSheet(
                              AddTxnSheet(existing: txn),
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                            );
                          },
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final text =
                                'Txn: ${txn.title}\nType: ${isIncome ? 'Income' : 'Expense'}\nCategory: ${txn.category}\nAmount: ${_money0.format(txn.amount)}\nDate: ${_dt.format(txn.createdAt)}';

                            try {
                              await Share.share(text);
                            } catch (e) {
                              await Clipboard.setData(
                                ClipboardData(text: text),
                              );
                              Get.showSnackbar(
                                GetSnackBar(
                                  message:
                                      'Share not ready. Copied to clipboard.',
                                  duration: 900.ms,
                                  margin: const EdgeInsets.all(16),
                                  borderRadius: 16,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.share_rounded),
                          label: const Text('Share'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () async {
                            await walletCtrl.removeTxn(txn.id);
                            Get.back();
                            Get.showSnackbar(
                              GetSnackBar(
                                message: 'Deleted',
                                duration: 900.ms,
                                margin: const EdgeInsets.all(16),
                                borderRadius: 16,
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: cs.error,
                          ),
                          icon: const Icon(Icons.delete_rounded),
                          label: const Text('Delete'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 220.ms)
        .slideY(begin: 0.12, curve: Curves.easeOutCubic);
  }
}
