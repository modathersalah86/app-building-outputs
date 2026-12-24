import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_controller.dart';
import '../widgets/common.dart';
import '../widgets/payment_instructions.dart';

Future<TopUpOrder?> showCheckoutSheet({
  required BuildContext context,
  required StoreController controller,
  required Game game,
  required GamePackage package,
  required String playerId,
}) {
  return showModalBottomSheet<TopUpOrder>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => CheckoutSheet(
      controller: controller,
      game: game,
      package: package,
      playerId: playerId,
    ),
  );
}

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({
    super.key,
    required this.controller,
    required this.game,
    required this.package,
    required this.playerId,
  });

  final StoreController controller;
  final Game game;
  final GamePackage package;
  final String playerId;

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final TextEditingController _refController = TextEditingController();
  PaymentMethod? _method;

  @override
  void dispose() {
    _refController.dispose();
    super.dispose();
  }

  void _submit(PaymentAccount? account) {
    if (account == null) return;
    HapticFeedback.mediumImpact();
    final order = widget.controller.placeOrder(
      game: widget.game,
      package: widget.package,
      playerId: widget.playerId,
      method: account.method,
      paymentRef: _refController.text,
    );
    if (order != null) Navigator.of(context).pop(order);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final accounts = widget.controller.enabledAccounts;

    PaymentAccount? selected;
    for (final account in accounts) {
      if (account.method == _method) {
        selected = account;
        break;
      }
    }
    selected ??= accounts.isEmpty ? null : accounts.first;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.6,
      maxChildSize: 0.96,
      snap: true,
      snapSizes: const [0.9],
      builder: (sheetContext, scrollController) {
        final viewInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.fromLTRB(20, 10, 20, 24 + viewInset),
            children: [
              const SheetHandle(),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'إتمام الطلب',
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'إغلاق',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _OrderSummaryCard(
                game: widget.game,
                package: widget.package,
                playerId: widget.playerId,
              ),
              const SizedBox(height: 18),
              Text(
                'طريقة الدفع',
                style: text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              if (accounts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline_rounded,
                          color: scheme.onErrorContainer),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'لا توجد طرق دفع مفعّلة حالياً. تواصل مع الإدارة لتفعيل طريقة دفع.',
                          style: text.bodySmall?.copyWith(
                            color: scheme.onErrorContainer,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final account in accounts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _MethodOption(
                      account: account,
                      selected: selected?.method == account.method,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _method = account.method);
                      },
                    ),
                  ),
              if (selected != null) ...[
                const SizedBox(height: 6),
                PaymentInstructionsPanel(
                  account: selected,
                  amount: widget.package.price,
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _refController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'رقم العملية / المرجع (اختياري)',
                  hintText: 'مثال: 8842',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
                onSubmitted: (_) => _submit(selected),
              ),
              const SizedBox(height: 8),
              Text(
                'بعد التحويل أدخل رقم العملية إن توفر ثم أكّد الطلب. سنراجع الدفع ونشحن حسابك مباشرة.',
                style: text.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: selected == null ? null : () => _submit(selected),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('تأكيد الطلب'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.game,
    required this.package,
    required this.playerId,
  });

  final Game game;
  final GamePackage package;
  final String playerId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GameAvatar(game: game, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: text.labelMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      package.title,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    if (package.bonus != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        package.bonus!,
                        style: text.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatSdg(package.price),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: scheme.primary,
                    ),
                  ),
                  Text(
                    'الإجمالي',
                    style: text.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.badge_outlined,
                  size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'آي دي اللاعب: $playerId',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MethodOption extends StatelessWidget {
  const _MethodOption({
    required this.account,
    required this.selected,
    required this.onTap,
  });

  final PaymentAccount account;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fg = selected ? scheme.onPrimaryContainer : scheme.onSurface;
    final subFg = selected
        ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                PaymentMethodBadge(
                  method: account.method,
                  size: 40,
                  background: selected ? scheme.surface : null,
                  foreground: selected ? scheme.primary : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        account.method.label,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        account.method.description,
                        style: text.bodySmall?.copyWith(color: subFg),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? scheme.onPrimaryContainer : scheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
