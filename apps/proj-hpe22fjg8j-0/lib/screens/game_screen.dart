import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_controller.dart';
import '../widgets/common.dart';
import 'checkout_sheet.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.controller,
    required this.gameId,
    required this.onOrderPlaced,
  });

  final StoreController controller;
  final String gameId;
  final VoidCallback onOrderPlaced;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _playerIdController = TextEditingController();
  String? _selectedPackageId;

  @override
  void dispose() {
    _playerIdController.dispose();
    super.dispose();
  }

  Future<void> _continue(Game game, GamePackage? package) async {
    if (package == null) {
      showAppSnack(context, 'لا توجد باقات متاحة لهذه اللعبة حالياً.');
      return;
    }
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();

    final order = await showCheckoutSheet(
      context: context,
      controller: widget.controller,
      game: game,
      package: package,
      playerId: _playerIdController.text.trim(),
    );
    if (order == null || !mounted) return;

    final awaiting = order.status == OrderStatus.awaitingPayment;
    showAppSnack(
      context,
      awaiting
          ? 'تم حفظ الطلب ${order.id}. أكمل الدفع من صفحة طلباتي.'
          : 'تم إرسال الطلب ${order.id} وسيتم مراجعته قريباً.',
    );
    widget.onOrderPlaced();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final text = Theme.of(context).textTheme;
        final game = widget.controller.gameById(widget.gameId);

        if (game == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('اللعبة غير متاحة')),
            body: CalmEmptyState(
              icon: Icons.sports_esports_outlined,
              title: 'هذه اللعبة لم تعد متاحة',
              message:
                  'ربما تم حذفها من المتجر. عد إلى الصفحة الرئيسية واختر لعبة أخرى.',
              action: FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('العودة للمتجر'),
              ),
            ),
          );
        }

        final packages = game.activePackages;
        GamePackage? selected;
        for (final pkg in packages) {
          if (pkg.id == _selectedPackageId) {
            selected = pkg;
            break;
          }
        }
        selected ??= packages.isEmpty ? null : packages.first;

        return Scaffold(
          appBar: AppBar(title: Text(game.name)),
          body: SafeArea(
            top: false,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  _GameHero(game: game, packageCount: packages.length),
                  const SizedBox(height: 20),
                  SectionHeader(
                    title: game.playerFieldLabel,
                    subtitle: 'تأكد من صحة الرقم، سيتم شحن الحساب عليه مباشرة.',
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _playerIdController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: game.playerFieldLabel,
                      hintText: game.playerFieldHint,
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) {
                        return 'أدخل ${game.playerFieldLabel} أولاً';
                      }
                      if (v.length < 4) {
                        return 'الرقم قصير جداً، تأكد من ${game.playerFieldLabel}';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  SectionHeader(
                    title: 'اختر الباقة',
                    subtitle: packages.isEmpty
                        ? 'لا توجد باقات متاحة لهذه اللعبة حالياً. عد لاحقاً أو جرّب لعبة أخرى.'
                        : 'اختر الباقة المناسبة لك، وستظهر التفاصيل في ملخص الطلب.',
                  ),
                  if (packages.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    for (final pkg in packages)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PackageTile(
                          game: game,
                          package: pkg,
                          selected: selected?.id == pkg.id,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedPackageId = pkg.id);
                          },
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'سيتم شحن الباقة تلقائياً بعد تأكيد الدفع. لا تحتاج إلى إرسال كلمة المرور.',
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          bottomNavigationBar: packages.isEmpty
              ? null
              : _BottomTotalBar(
                  price: selected?.price ?? 0,
                  onContinue: () => _continue(game, selected),
                ),
        );
      },
    );
  }
}

class _GameHero extends StatelessWidget {
  const _GameHero({required this.game, required this.packageCount});

  final Game game;
  final int packageCount;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final top = Color.lerp(game.accent, Colors.black, 0.32)!;
    final bottom = Color.lerp(game.accent, Colors.black, 0.6)!;
    final onHero = Colors.white;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [top, bottom],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -20,
            bottom: -24,
            child: Icon(
              game.icon,
              size: 130,
              color: onHero.withValues(alpha: 0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: onHero.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(game.icon, color: onHero, size: 34),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.name,
                        style: text.titleLarge?.copyWith(
                          color: onHero,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        game.subtitle,
                        style: text.bodyMedium?.copyWith(
                          color: onHero.withValues(alpha: 0.9),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _HeroPill(
                              icon: Icons.bolt_rounded, label: 'شحن فوري'),
                          _HeroPill(
                            icon: Icons.inventory_2_outlined,
                            label: '$packageCount باقات',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile({
    required this.game,
    required this.package,
    required this.selected,
    required this.onTap,
  });

  final Game game;
  final GamePackage package;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fg = selected ? scheme.onPrimaryContainer : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: '${package.title}، ${formatSdg(package.price)}',
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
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
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.surface
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    game.currencyIcon,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        package.title,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                      if (package.bonus != null) ...[
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? scheme.onPrimaryContainer
                                    .withValues(alpha: 0.1)
                                : scheme.tertiaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            package.bonus!,
                            style: text.labelSmall?.copyWith(
                              color: selected
                                  ? scheme.onPrimaryContainer
                                  : scheme.onTertiaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatSdg(package.price),
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color:
                          selected ? scheme.onPrimaryContainer : scheme.outline,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomTotalBar extends StatelessWidget {
  const _BottomTotalBar({required this.price, required this.onContinue});

  final int price;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'الإجمالي',
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    formatSdg(price),
                    textAlign: TextAlign.end,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onContinue,
                icon: const Icon(Icons.lock_outline_rounded, size: 20),
                label: const Text('متابعة الدفع'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
