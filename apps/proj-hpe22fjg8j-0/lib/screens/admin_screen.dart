import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'manage_packages_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.controller});

  final StoreController controller;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'نظرة عامة'),
            Tab(text: 'الألعاب'),
            Tab(text: 'الطلبات'),
            Tab(text: 'المدفوعات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OverviewTab(
            controller: controller,
            onOpenOrders: () => _tabController.animateTo(2),
            onOpenGames: () => _tabController.animateTo(1),
          ),
          _GamesTab(controller: controller),
          _OrdersTab(controller: controller),
          _PaymentsTab(controller: controller),
        ],
      ),
    );
  }
}

class _InlineEmptyCard extends StatelessWidget {
  const _InlineEmptyCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.controller,
    required this.onOpenOrders,
    required this.onOpenGames,
  });

  final StoreController controller;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenGames;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final completedColors = OrderStatus.completed.colors(scheme);

    Widget statRow(Widget first, Widget second) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.space_dashboard_outlined,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملخص المتجر',
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تابع الطلبات والألعاب وطرق الدفع من مكان واحد.',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        statRow(
          _StatCard(
            label: 'إجمالي الطلبات',
            value: '${controller.orders.length}',
            icon: Icons.receipt_long_rounded,
            background: scheme.primaryContainer,
            foreground: scheme.onPrimaryContainer,
          ),
          _StatCard(
            label: 'قيد المعالجة',
            value: '${controller.activeOrdersCount}',
            icon: Icons.pending_actions_rounded,
            background: scheme.tertiaryContainer,
            foreground: scheme.onTertiaryContainer,
          ),
        ),
        const SizedBox(height: 12),
        statRow(
          _StatCard(
            label: 'طلبات مكتملة',
            value: '${controller.completedCount}',
            icon: Icons.task_alt_rounded,
            background: completedColors.background,
            foreground: completedColors.foreground,
          ),
          _StatCard(
            label: 'المبيعات المكتملة (ج.س)',
            value: formatAmount(controller.revenue),
            icon: Icons.payments_rounded,
            background: scheme.secondaryContainer,
            foreground: scheme.onSecondaryContainer,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onOpenOrders,
            icon: const Icon(Icons.receipt_long_rounded),
            label: const Text('إدارة الطلبات'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onOpenGames,
            icon: const Icon(Icons.sports_esports_outlined),
            label: const Text('إدارة الألعاب'),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: SectionHeader(
                title: 'أحدث الطلبات',
                subtitle: 'آخر الطلبات الواردة إلى المتجر.',
              ),
            ),
            TextButton(onPressed: onOpenOrders, child: const Text('عرض الكل')),
          ],
        ),
        const SizedBox(height: 8),
        if (controller.orders.isEmpty)
          const _InlineEmptyCard(
            icon: Icons.receipt_long_outlined,
            title: 'لا توجد طلبات بعد',
            message: 'عندما ينشئ العملاء طلبات جديدة ستظهر هنا مباشرة.',
          )
        else
          for (final order in controller.orders.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AdminOrderMiniCard(order: order),
            ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: foreground),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: text.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: text.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminOrderMiniCard extends StatelessWidget {
  const _AdminOrderMiniCard({required this.order});

  final TopUpOrder order;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccentAvatar(
              accent: order.gameAccent, icon: order.gameIcon, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.packageTitle,
                  style: text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${order.gameName} • ${order.id}',
                  style:
                      text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusChip(status: order.status),
                    InfoPill(
                        icon: order.method.icon, label: order.method.label),
                    InfoPill(
                      icon: Icons.payments_outlined,
                      label: formatSdg(order.price),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GamesTab extends StatelessWidget {
  const _GamesTab({required this.controller});

  final StoreController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const SectionHeader(
          title: 'إدارة الألعاب',
          subtitle:
              'أضف الألعاب وعدّلها، وتحكم في ظهورها وباقاتها داخل المتجر.',
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _openGameDialog(context, controller, null),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة لعبة'),
          ),
        ),
        const SizedBox(height: 16),
        if (controller.games.isEmpty)
          const _InlineEmptyCard(
            icon: Icons.sports_esports_outlined,
            title: 'لا توجد ألعاب بعد',
            message: 'أضف أول لعبة لتظهر في المتجر، ثم أضف لها الباقات.',
          )
        else
          for (final game in controller.games)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AdminGameCard(controller: controller, game: game),
            ),
      ],
    );
  }
}

class _AdminGameCard extends StatelessWidget {
  const _AdminGameCard({required this.controller, required this.game});

  final StoreController controller;
  final Game game;

  Future<void> _delete(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'حذف اللعبة؟',
      message:
          'سيتم حذف "${game.name}" وجميع باقاتها (${game.packages.length}) من المتجر. لن تتأثر الطلبات السابقة.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    controller.deleteGame(game.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('تم حذف ${game.name}')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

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
              AccentAvatar(accent: game.accent, icon: game.icon, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      game.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: game.active ? 'إخفاء من المتجر' : 'إظهار في المتجر',
                child: Switch(
                  value: game.active,
                  onChanged: (value) =>
                      controller.setGameActive(game.id, value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              InfoPill(
                icon: Icons.inventory_2_outlined,
                label: '${game.packages.length} باقة',
              ),
              InfoPill(
                icon: game.active
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                label: game.active ? 'ظاهرة في المتجر' : 'مخفية من المتجر',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ManagePackagesScreen(
                        controller: controller,
                        gameId: game.id,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.inventory_2_outlined, size: 18),
                label: const Text('إدارة الباقات'),
              ),
              TextButton.icon(
                onPressed: () => _openGameDialog(context, controller, game),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('تعديل'),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                onPressed: () => _delete(context),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('حذف'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> _openGameDialog(
  BuildContext context,
  StoreController controller,
  Game? game,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => _GameFormDialog(controller: controller, game: game),
  );
}

class _GameFormDialog extends StatefulWidget {
  const _GameFormDialog({required this.controller, this.game});

  final StoreController controller;
  final Game? game;

  @override
  State<_GameFormDialog> createState() => _GameFormDialogState();
}

class _GameFormDialogState extends State<_GameFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _playerLabelController;
  late final TextEditingController _playerHintController;
  late int _accentValue;
  late bool _active;

  @override
  void initState() {
    super.initState();
    final game = widget.game;
    _nameController = TextEditingController(text: game?.name ?? '');
    _subtitleController = TextEditingController(text: game?.subtitle ?? '');
    _playerLabelController = TextEditingController(
      text: game?.playerFieldLabel ?? 'آي دي اللاعب',
    );
    _playerHintController = TextEditingController(
      text: game?.playerFieldHint ?? 'أدخل الآي دي الخاص بك',
    );
    _accentValue = game?.accentValue ?? kGameAccentChoices[2].toARGB32();
    _active = game?.active ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _playerLabelController.dispose();
    _playerHintController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    final subtitle = _subtitleController.text.trim();
    final playerLabel = _playerLabelController.text.trim();
    final playerHint = _playerHintController.text.trim();

    if (widget.game == null) {
      widget.controller.addGame(
        name: name,
        subtitle: subtitle.isEmpty ? 'شحن $name' : subtitle,
        accentValue: _accentValue,
        playerFieldLabel: playerLabel.isEmpty ? 'آي دي اللاعب' : playerLabel,
        playerFieldHint:
            playerHint.isEmpty ? 'أدخل الآي دي الخاص بك' : playerHint,
        active: _active,
      );
    } else {
      widget.controller.updateGame(
        widget.game!.id,
        name: name,
        subtitle: subtitle.isEmpty ? 'شحن $name' : subtitle,
        accentValue: _accentValue,
        playerFieldLabel: playerLabel.isEmpty ? 'آي دي اللاعب' : playerLabel,
        playerFieldHint:
            playerHint.isEmpty ? 'أدخل الآي دي الخاص بك' : playerHint,
        active: _active,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.game != null;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      scrollable: true,
      title: Text(editing ? 'تعديل اللعبة' : 'إضافة لعبة جديدة'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'اسم اللعبة',
                  hintText: 'مثال: كول أوف ديوتي',
                  prefixIcon: Icon(Icons.sports_esports_outlined),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'أدخل اسم اللعبة'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subtitleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'وصف قصير (اختياري)',
                  hintText: 'مثال: شحن شدات اللعبة',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _playerLabelController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'اسم حقل اللاعب',
                  hintText: 'مثال: آي دي اللاعب',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _playerHintController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'تلميح حقل اللاعب (اختياري)',
                  hintText: 'مثال: أدخل رقم الآي دي',
                  prefixIcon: Icon(Icons.info_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'لون اللعبة',
                style: text.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < kGameAccentChoices.length; i++)
                    Builder(
                      builder: (context) {
                        final color = kGameAccentChoices[i];
                        final selected = _accentValue == color.toARGB32();
                        return Semantics(
                          button: true,
                          selected: selected,
                          label: 'لون اللعبة ${i + 1}',
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _accentValue = color.toARGB32());
                            },
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Color.lerp(color, Colors.black, 0.3),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: scheme.onSurface,
                                  width: selected ? 3 : 0,
                                ),
                              ),
                              child: selected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    )
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _active,
                onChanged: (value) => setState(() => _active = value),
                title: Text(
                  'ظاهرة في المتجر',
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  'يمكن للعملاء رؤية اللعبة وطلب باقاتها.',
                  style:
                      text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _save,
                child: Text(editing ? 'حفظ' : 'إضافة'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OrdersTab extends StatefulWidget {
  const _OrdersTab({required this.controller});

  final StoreController controller;

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final allOrders = controller.orders;
    final filtered = _filter == null
        ? allOrders
        : allOrders.where((o) => o.status == _filter).toList(growable: false);

    final filters = <({String label, OrderStatus? status, int count})>[
      (label: 'الكل', status: null, count: allOrders.length),
      for (final status in OrderStatus.values)
        (
          label: status.label,
          status: status,
          count: controller.countOrders(status)
        ),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in filters)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text('${filter.label} (${filter.count})'),
                      selected: _filter == filter.status,
                      onSelected: (_) =>
                          setState(() => _filter = filter.status),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? CalmEmptyState(
                  icon: Icons.filter_list_off_rounded,
                  title: 'لا توجد طلبات في هذه الحالة',
                  message: 'جرّب اختيار حالة أخرى أو اعرض كل الطلبات.',
                  action: OutlinedButton.icon(
                    onPressed: () => setState(() => _filter = null),
                    icon: const Icon(Icons.clear_all_rounded),
                    label: const Text('عرض كل الطلبات'),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _AdminOrderCard(
                    controller: controller,
                    order: filtered[index],
                  ),
                ),
        ),
      ],
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  const _AdminOrderCard({required this.controller, required this.order});

  final StoreController controller;
  final TopUpOrder order;

  void _update(BuildContext context, String message, VoidCallback action) {
    final messenger = ScaffoldMessenger.of(context);
    action();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _reject(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'رفض الطلب؟',
      message:
          'سيظهر الطلب ${order.id} للعميل كمرفوض. يمكنك إعادة فتحه لاحقاً إذا لزم الأمر.',
      confirmLabel: 'رفض الطلب',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    controller.rejectOrder(order.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('تم رفض الطلب ${order.id}')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final actions = <Widget>[];
    switch (order.status) {
      case OrderStatus.awaitingPayment:
        actions.add(
          FilledButton.tonalIcon(
            onPressed: () => _update(
              context,
              'تم تحويل الطلب ${order.id} إلى قيد المراجعة',
              () => controller.markPaidByAdmin(order.id),
            ),
            icon: const Icon(Icons.price_check_rounded, size: 18),
            label: const Text('تأكيد الدفع'),
          ),
        );
      case OrderStatus.underReview:
        actions.add(
          FilledButton.tonalIcon(
            onPressed: () => _update(
              context,
              'تم إكمال الطلب ${order.id} وشحن اللاعب',
              () => controller.completeOrder(order.id),
            ),
            icon: const Icon(Icons.task_alt_rounded, size: 18),
            label: const Text('إكمال الطلب'),
          ),
        );
        actions.add(
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error.withValues(alpha: 0.6)),
            ),
            onPressed: () => _reject(context),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: const Text('رفض'),
          ),
        );
      case OrderStatus.rejected:
        actions.add(
          OutlinedButton.icon(
            onPressed: () => _update(
              context,
              'تمت إعادة فتح الطلب ${order.id} للمراجعة',
              () => controller.reopenOrder(order.id),
            ),
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: const Text('إعادة فتح الطلب'),
          ),
        );
      case OrderStatus.completed:
        break;
    }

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
                  accent: order.gameAccent, icon: order.gameIcon, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.packageTitle,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.gameName} • ${order.id}',
                      style: text.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StatusChip(status: order.status),
                    ),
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
              if (order.paymentRef != null && order.paymentRef!.isNotEmpty)
                InfoPill(
                  icon: Icons.receipt_long_outlined,
                  label: 'المرجع: ${order.paymentRef}',
                ),
              InfoPill(
                  icon: Icons.schedule_rounded,
                  label: formatDateTime(order.createdAt)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatSdg(order.price),
            style: text.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: scheme.primary,
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentsTab extends StatelessWidget {
  const _PaymentsTab({required this.controller});

  final StoreController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final anyEnabled = controller.enabledAccounts.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const SectionHeader(
          title: 'طرق الدفع',
          subtitle:
              'أرقام المحافظ والحسابات التي يحوّل إليها العملاء. عدّلها أو أوقف أي طريقة مؤقتاً.',
        ),
        const SizedBox(height: 12),
        if (!anyEnabled) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: scheme.onErrorContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'كل طرق الدفع متوقفة حالياً، ولن يتمكن العملاء من إتمام الطلبات. فعّل طريقة واحدة على الأقل.',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onErrorContainer,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        for (final account in controller.paymentAccounts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child:
                _PaymentAccountCard(controller: controller, account: account),
          ),
      ],
    );
  }
}

class _PaymentAccountCard extends StatelessWidget {
  const _PaymentAccountCard({required this.controller, required this.account});

  final StoreController controller;
  final PaymentAccount account;

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: account.accountNumber));
    showAppSnack(context, 'تم نسخ رقم ${account.method.label}');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final enabledColors = OrderStatus.completed.colors(scheme);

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
            children: [
              PaymentMethodBadge(method: account.method, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          account.method.label,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: account.enabled
                                ? enabledColors.background
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            account.enabled ? 'مفعّل' : 'متوقف',
                            style: text.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: account.enabled
                                  ? enabledColors.foreground
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      account.method.description,
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message:
                    account.enabled ? 'إيقاف طريقة الدفع' : 'تفعيل طريقة الدفع',
                child: Switch(
                  value: account.enabled,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    controller.updateAccount(account.method, enabled: value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.numbers_rounded,
                    size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: SelectableText(
                    account.accountNumber,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'نسخ الرقم',
                  onPressed: () => _copy(context),
                  icon: const Icon(Icons.copy_rounded, size: 19),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.person_outline_rounded,
                  size: 17, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  account.accountName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              TextButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => _AccountFormDialog(
                    controller: controller,
                    account: account,
                  ),
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('تعديل'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountFormDialog extends StatefulWidget {
  const _AccountFormDialog({required this.controller, required this.account});

  final StoreController controller;
  final PaymentAccount account;

  @override
  State<_AccountFormDialog> createState() => _AccountFormDialogState();
}

class _AccountFormDialogState extends State<_AccountFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _numberController;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _numberController =
        TextEditingController(text: widget.account.accountNumber);
    _nameController = TextEditingController(text: widget.account.accountName);
  }

  @override
  void dispose() {
    _numberController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.controller.updateAccount(
      widget.account.method,
      accountNumber: _numberController.text,
      accountName: _nameController.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      scrollable: true,
      title: Text('تعديل ${widget.account.method.label}'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _numberController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'رقم المحفظة / الحساب',
                  hintText: 'مثال: 0912345678',
                  prefixIcon: Icon(Icons.numbers_rounded),
                ),
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.length < 6)
                    return 'أدخل رقماً صحيحاً (6 أرقام على الأقل)';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'اسم المستفيد',
                  hintText: 'مثال: GameTopUp Sudan',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'أدخل اسم المستفيد'
                    : null,
              ),
              const SizedBox(height: 8),
              Text(
                'ستظهر هذه البيانات للعميل أثناء إتمام الطلب.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _save,
                child: const Text('حفظ'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
