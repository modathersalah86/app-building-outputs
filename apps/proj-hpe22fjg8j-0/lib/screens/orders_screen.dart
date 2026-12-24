import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_controller.dart';
import '../widgets/common.dart';
import '../widgets/payment_instructions.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({
    super.key,
    required this.controller,
    required this.onShop,
    required this.onReorder,
  });

  final StoreController controller;
  final VoidCallback onShop;
  final ValueChanged<String> onReorder;

  Future<void> _openPaymentSheet(BuildContext context, TopUpOrder order) async {
    HapticFeedback.lightImpact();
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => _SubmitPaymentSheet(controller: controller, order: order),
    );
    if (done == true && context.mounted) {
      showAppSnack(
        context,
        'تم إرسال إشعار الدفع للطلب ${order.id}. سنراجعه قريباً.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final orders = controller.orders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلباتي'),
        actions: [
          if (orders.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${orders.length} طلب',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: orders.isEmpty
          ? CalmEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'لا توجد طلبات بعد',
              message:
                  'ابدأ بشحن أول لعبة لك من المتجر، وستظهر حالة طلبك هنا خطوة بخطوة.',
              action: FilledButton.icon(
                onPressed: onShop,
                icon: const Icon(Icons.storefront_rounded),
                label: const Text('تسوق الآن'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                for (final order in orders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CustomerOrderCard(
                      controller: controller,
                      order: order,
                      onPay: () => _openPaymentSheet(context, order),
                      onReorder: () => onReorder(order.gameId),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _CustomerOrderCard extends StatelessWidget {
  const _CustomerOrderCard({
    required this.controller,
    required this.order,
    required this.onPay,
    required this.onReorder,
  });

  final StoreController controller;
  final TopUpOrder order;
  final VoidCallback onPay;
  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final game = controller.gameById(order.gameId);
    final canReorder =
        game != null && game.active && game.activePackages.isNotEmpty;
    final statusColors = order.status.colors(scheme);

    final message = switch (order.status) {
      OrderStatus.awaitingPayment =>
        'أكمل الدفع عبر إحدى الطرق المتاحة ثم اضغط "لقد قمت بالدفع".',
      OrderStatus.underReview =>
        'نراجع عملية الدفع الآن، وسنشحن حسابك فور التأكيد.',
      OrderStatus.completed => 'تم شحن حسابك بنجاح. استمتع باللعبة!',
      OrderStatus.rejected =>
        'لم نتمكن من تأكيد الدفع. تحقق من البيانات أو أعد الطلب.',
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AccentAvatar(
                accent: order.gameAccent,
                icon: order.gameIcon,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.gameName,
                      style: text.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.packageTitle,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StatusChip(status: order.status),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              InfoPill(
                  icon: Icons.badge_outlined,
                  label: 'الآي دي: ${order.playerId}'),
              InfoPill(icon: order.method.icon, label: order.method.label),
              InfoPill(icon: Icons.tag_rounded, label: order.id),
              if (order.paymentRef != null && order.paymentRef!.isNotEmpty)
                InfoPill(
                  icon: Icons.receipt_long_outlined,
                  label: 'المرجع: ${order.paymentRef}',
                ),
              InfoPill(
                icon: Icons.schedule_rounded,
                label: formatDateTime(order.createdAt),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 10),
          Text(
            formatSdg(order.price),
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: statusColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(order.status.icon,
                    size: 18, color: statusColors.foreground),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: text.bodySmall?.copyWith(
                      color: statusColors.foreground,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (order.status == OrderStatus.awaitingPayment) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: onPay,
                icon: const Icon(Icons.payments_outlined),
                label: const Text('لقد قمت بالدفع'),
              ),
            ),
          ] else if (canReorder && order.status != OrderStatus.underReview) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onReorder,
                icon: const Icon(Icons.replay_rounded),
                label: Text(
                  order.status == OrderStatus.completed
                      ? 'شحن مرة أخرى'
                      : 'إعادة الطلب',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubmitPaymentSheet extends StatefulWidget {
  const _SubmitPaymentSheet({required this.controller, required this.order});

  final StoreController controller;
  final TopUpOrder order;

  @override
  State<_SubmitPaymentSheet> createState() => _SubmitPaymentSheetState();
}

class _SubmitPaymentSheetState extends State<_SubmitPaymentSheet> {
  final TextEditingController _refController = TextEditingController();

  @override
  void dispose() {
    _refController.dispose();
    super.dispose();
  }

  void _submit() {
    HapticFeedback.mediumImpact();
    widget.controller.submitPayment(widget.order.id, _refController.text);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final order = widget.order;
    final account = widget.controller.accountFor(order.method);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      snap: true,
      snapSizes: const [0.8],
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
                      'تأكيد الدفع',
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
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AccentAvatar(
                      accent: order.gameAccent,
                      icon: order.gameIcon,
                      size: 44,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.gameName,
                            style: text.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            order.packageTitle,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'رقم الطلب: ${order.id}',
                            style: text.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatSdg(order.price),
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (account != null)
                PaymentInstructionsPanel(account: account, amount: order.price)
              else
                _NoticePanel(
                  icon: Icons.error_outline_rounded,
                  message:
                      'تعذّر العثور على بيانات ${order.method.label}. تواصل مع الإدارة قبل التحويل.',
                  background: scheme.errorContainer,
                  foreground: scheme.onErrorContainer,
                ),
              if (account != null && !account.enabled) ...[
                const SizedBox(height: 10),
                _NoticePanel(
                  icon: Icons.warning_amber_rounded,
                  message:
                      'هذه الطريقة متوقفة مؤقتاً. إن كنت قد حوّلت المبلغ مسبقاً فأدخل رقم العملية وأكّد الدفع.',
                  background: scheme.surfaceContainerHighest,
                  foreground: scheme.onSurfaceVariant,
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
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              Text(
                'بعد التأكيد سيتحول الطلب إلى "قيد المراجعة" حتى يتحقق فريقنا من الدفع.',
                style: text.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('تأكيد الدفع'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NoticePanel extends StatelessWidget {
  const _NoticePanel({
    required this.icon,
    required this.message,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String message;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: foreground,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
