import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../widgets/common.dart';
import 'order_review_screen.dart';

enum _OrderFilter { all, pending, approved, rejected }

extension on _OrderFilter {
  String get label => switch (this) {
        _OrderFilter.all => 'الكل',
        _OrderFilter.pending => 'بانتظار الموافقة',
        _OrderFilter.approved => 'تمت الموافقة',
        _OrderFilter.rejected => 'مرفوضة',
      };

  IconData get icon => switch (this) {
        _OrderFilter.all => Icons.all_inbox_outlined,
        _OrderFilter.pending => Icons.hourglass_top_rounded,
        _OrderFilter.approved => Icons.check_circle_outline_rounded,
        _OrderFilter.rejected => Icons.cancel_outlined,
      };

  bool matches(Order order) {
    return switch (this) {
      _OrderFilter.all => true,
      _OrderFilter.pending => order.status == OrderStatus.pending,
      _OrderFilter.approved => order.status == OrderStatus.approved,
      _OrderFilter.rejected => order.status == OrderStatus.rejected,
    };
  }
}

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key, required this.onShowServices});

  final VoidCallback onShowServices;

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  _OrderFilter _filter = _OrderFilter.all;

  int _countFor(AppStore store, _OrderFilter filter) {
    return store.orders.where(filter.matches).length;
  }

  void _openOrder(Order order) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderReviewScreen(orderId: order.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final List<Order> orders =
        store.orders.where(_filter.matches).toList(growable: false);
    final bool hasAnyOrders = store.orders.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الطلبات'),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: BrandMark(size: 36),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  for (final _OrderFilter filter in _OrderFilter.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        avatar: Icon(filter.icon, size: 18),
                        label: Text(
                          '${filter.label} (${_countFor(store, filter)})',
                        ),
                        selected: _filter == filter,
                        onSelected: (selected) {
                          if (!selected) {
                            return;
                          }
                          HapticFeedback.selectionClick();
                          setState(() => _filter = filter);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: orders.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      child: hasAnyOrders
                          ? AppEmptyState(
                              icon: Icons.filter_alt_off_rounded,
                              title: 'لا توجد طلبات في هذا التصنيف',
                              message:
                                  'جرّب تصنيفاً آخر لمراجعة طلبات العملاء.',
                              actionLabel: 'عرض كل الطلبات',
                              actionIcon: Icons.filter_alt_off_rounded,
                              onAction: () {
                                HapticFeedback.selectionClick();
                                setState(() => _filter = _OrderFilter.all);
                              },
                            )
                          : AppEmptyState(
                              icon: Icons.inbox_outlined,
                              title: 'لا توجد طلبات بعد',
                              message:
                                  'ستظهر هنا طلبات العملاء الجديدة فور إرسالها من المتجر.',
                              actionLabel: 'إدارة الخدمات',
                              actionIcon: Icons.dashboard_customize_outlined,
                              onAction: widget.onShowServices,
                            ),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final Order order = orders[index];
                          return _AdminOrderCard(
                            order: order,
                            onTap: () => _openOrder(order),
                          );
                        },
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  const _AdminOrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final BorderRadius radius = BorderRadius.circular(20);

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StatusChip(status: order.status),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.id,
                    textDirection: TextDirection.ltr,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                order.service.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _IconLabel(
                    icon: Icons.person_outline_rounded,
                    label: order.customerName,
                  ),
                  _IconLabel(
                    icon: Icons.payments_outlined,
                    label: formatEGP(order.amount),
                  ),
                  _IconLabel(
                    icon: Icons.schedule_rounded,
                    label: formatDateTime(order.createdAt),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PaymentMethodLabel(method: order.paymentMethod),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.rate_review_outlined, size: 18),
                    label: const Text('مراجعة'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconLabel extends StatelessWidget {
  const _IconLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
