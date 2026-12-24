import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import 'common.dart';

class PaymentInstructionsPanel extends StatelessWidget {
  const PaymentInstructionsPanel({
    super.key,
    required this.account,
    required this.amount,
  });

  final PaymentAccount account;
  final int amount;

  void _copyNumber(BuildContext context) {
    Clipboard.setData(ClipboardData(text: account.accountNumber));
    showAppSnack(context, 'تم نسخ رقم ${account.method.label}');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fg = scheme.onSecondaryContainer;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 20, color: fg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'حوّل ${formatSdg(amount)} إلى ${account.method.label} على الرقم:',
                  style: text.bodySmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  account.accountNumber,
                  style: text.titleMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'نسخ الرقم',
                onPressed: () => _copyNumber(context),
                icon: Icon(Icons.copy_rounded, color: fg, size: 20),
              ),
            ],
          ),
          Text(
            'اسم المستفيد: ${account.accountName}',
            style: text.labelSmall?.copyWith(
              color: fg.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
