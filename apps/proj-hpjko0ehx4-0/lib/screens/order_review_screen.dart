import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../widgets/common.dart';

class OrderReviewScreen extends StatelessWidget {
  const OrderReviewScreen({super.key, required this.orderId});

  final String orderId;

  Future<void> _approve(
    BuildContext context,
    AppStore store,
    Order order,
  ) async {
    HapticFeedback.mediumImpact();
    store.approveOrder(order.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('تمت الموافقة على الطلب.')),
      );
  }

  Future<void> _reject(
    BuildContext context,
    AppStore store,
    Order order,
  ) async {
    final String? reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _RejectOrderDialog(),
    );
    if (reason == null || !context.mounted) {
      return;
    }
    HapticFeedback.mediumImpact();
    store.rejectOrder(order.id, reason);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('تم رفض الطلب وإبلاغ العميل بالسبب.')),
      );
  }

  String _statusMessage(Order order) {
    return switch (order.status) {
      OrderStatus.pending => 'راجع إشعار التحويل ثم اختر الموافقة أو الرفض.',
      OrderStatus.approved =>
        'تمت الموافقة على الطلب، ويمكن تجهيز الخدمة للعميل.',
      OrderStatus.rejected => 'تم رفض الطلب. راجع ملاحظة الرفض في الأسفل.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final Order? order = store.orderById(orderId);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('مراجعة الطلب')),
        body: Center(
          child: SingleChildScrollView(
            child: AppEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'الطلب غير موجود',
              message: 'ربما لم يعد هذا الطلب متاحاً للمراجعة.',
              actionLabel: 'العودة إلى الطلبات',
              actionIcon: Icons.arrow_forward_rounded,
              onAction: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      );
    }

    final Color statusForeground = orderStatusForeground(context, order.status);
    final Color statusBackground = orderStatusBackground(context, order.status);

    return Scaffold(
      appBar: AppBar(title: const Text('مراجعة الطلب')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: statusForeground.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        order.status.icon,
                        size: 26,
                        color: statusForeground,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.status.label,
                            style: textTheme.titleLarge?.copyWith(
                              color: statusForeground,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _statusMessage(order),
                            style: textTheme.bodySmall?.copyWith(
                              color: statusForeground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ReviewSection(
                icon: Icons.receipt_long_outlined,
                title: 'تفاصيل الطلب',
                child: Column(
                  children: [
                    _ReviewMetaRow(
                      label: 'رقم الطلب',
                      value: order.id,
                      ltr: true,
                    ),
                    _ReviewMetaRow(
                      label: 'تاريخ الإرسال',
                      value: formatDateTime(order.createdAt),
                    ),
                    _ReviewMetaRow(
                      label: 'طريقة الدفع',
                      value: order.paymentMethod.label,
                    ),
                    _ReviewMetaRow(
                      label: 'الرقم المرجعي',
                      value: order.receipt.reference,
                      ltr: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ReviewSection(
                icon: Icons.shopping_bag_outlined,
                title: 'الخدمة المطلوبة',
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ServiceArtwork(
                      service: order.service,
                      size: 64,
                      radius: 16,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.service.title,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            order.service.category,
                            style: textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            formatEGP(order.amount),
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ReviewSection(
                icon: Icons.person_outline_rounded,
                title: 'بيانات العميل',
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                      child: Text(
                        initialOf(order.customerName),
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.customerName,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            order.customerEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.left,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(
                title: 'إشعار التحويل',
                subtitle:
                    'طابق المبلغ والرقم المرجعي مع الصورة قبل اتخاذ القرار.',
              ),
              const SizedBox(height: 12),
              ReceiptPreview(
                receipt: order.receipt,
                method: order.paymentMethod,
                amount: order.amount,
                serviceTitle: order.service.title,
                orderId: order.id,
              ),
              if (order.status != OrderStatus.pending &&
                  order.reviewedAt != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 20,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'تمت المعالجة في ${formatDateTime(order.reviewedAt!)}',
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (order.status == OrderStatus.rejected &&
                          order.adminNote.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'ملاحظة الرفض',
                          style: textTheme.labelMedium?.copyWith(
                            color: scheme.error,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.adminNote,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: order.status == OrderStatus.pending
          ? _ReviewActionBar(
              onReject: () => _reject(context, store, order),
              onApprove: () => _approve(context, store, order),
            )
          : null,
    );
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ReviewMetaRow extends StatelessWidget {
  const _ReviewMetaRow({
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RejectOrderDialog extends StatefulWidget {
  const _RejectOrderDialog();

  @override
  State<_RejectOrderDialog> createState() => _RejectOrderDialogState();
}

class _RejectOrderDialogState extends State<_RejectOrderDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      scrollable: true,
      icon: Icon(Icons.report_gmailerrorred_rounded, color: scheme.error),
      title: const Text('رفض الطلب؟'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'سيظهر الطلب للعميل كطلب مرفوض. يمكنك إضافة سبب مختصر لتوضيح القرار.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLength: 120,
            maxLines: 3,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'سبب الرفض (اختياري)',
              hintText: 'مثال: المبلغ المحوّل لا يطابق قيمة الطلب',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('رفض الطلب'),
        ),
      ],
    );
  }
}

class _ReviewActionBar extends StatelessWidget {
  const _ReviewActionBar({required this.onReject, required this.onApprove});

  final VoidCallback onReject;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.error,
                        side: BorderSide(
                          color: scheme.error.withValues(alpha: 0.7),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      onPressed: onReject,
                      icon: const Icon(Icons.close_rounded),
                      label: const Text('رفض'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      onPressed: onApprove,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('موافقة'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
