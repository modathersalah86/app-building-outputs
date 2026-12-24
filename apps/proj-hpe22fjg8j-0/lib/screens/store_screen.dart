import 'package:flutter/material.dart';

import '../models.dart';
import '../store_controller.dart';
import '../widgets/common.dart';
import 'game_screen.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({
    super.key,
    required this.controller,
    required this.onOpenAdmin,
    required this.onOrderPlaced,
  });

  final StoreController controller;
  final VoidCallback onOpenAdmin;
  final VoidCallback onOrderPlaced;

  void _openGame(BuildContext context, Game game) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          controller: controller,
          gameId: game.id,
          onOrderPlaced: onOrderPlaced,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final games = controller.activeGames;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    scheme.primary,
                    Color.lerp(scheme.primary, scheme.tertiary, 0.5)!
                  ],
                ),
              ),
              child: Icon(Icons.sports_esports_rounded,
                  color: scheme.onPrimary, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GameTopUp Sudan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: scheme.onSurface,
                        ),
                  ),
                  Text(
                    'شحن ألعابك في السودان',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          const _HeroBanner(),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              InfoPill(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'دفع محلي'),
              InfoPill(icon: Icons.bolt_rounded, label: 'شحن خلال دقائق'),
              InfoPill(
                  icon: Icons.verified_user_outlined, label: 'متابعة كل طلب'),
            ],
          ),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'اختر لعبتك',
            subtitle: 'اضغط على اللعبة لعرض الباقات المتاحة والشحن الفوري.',
          ),
          const SizedBox(height: 12),
          if (games.isEmpty)
            _NoGamesCard(onOpenAdmin: onOpenAdmin)
          else
            for (final game in games)
              _GameCard(game: game, onTap: () => _openGame(context, game)),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'طرق الدفع',
            subtitle: 'ادفع محلياً عبر المحافظ الإلكترونية وتطبيق بنكك.',
          ),
          const SizedBox(height: 12),
          _PaymentMethodsSummary(controller: controller),
          const SizedBox(height: 24),
          const SectionHeader(title: 'كيف يعمل الشحن؟'),
          const SizedBox(height: 12),
          const _HowItWorksCard(),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final onPrimary = scheme.onPrimary;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            scheme.primary,
            Color.lerp(scheme.primary, scheme.tertiary, 0.55)!,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -26,
            bottom: -30,
            child: Icon(
              Icons.sports_esports_rounded,
              size: 150,
              color: onPrimary.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            right: -34,
            top: -34,
            child: Container(
              width: 124,
              height: 124,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onPrimary.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: onPrimary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded, size: 16, color: onPrimary),
                      const SizedBox(width: 4),
                      Text(
                        'شحن فوري وآمن',
                        style: text.labelSmall?.copyWith(
                          color: onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'اشحن فري فاير و ببجي بسهولة',
                  style: text.headlineSmall?.copyWith(
                    color: onPrimary,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'اختر الباقة، ادفع بأوكاش أو ماي كاش أو بنكك، ودعنا نوصل الشحن إلى حسابك خلال دقائق.',
                  style: text.bodyMedium?.copyWith(
                    color: onPrimary.withValues(alpha: 0.92),
                    height: 1.55,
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

class _NoGamesCard extends StatelessWidget {
  const _NoGamesCard({required this.onOpenAdmin});

  final VoidCallback onOpenAdmin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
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
            child: Icon(Icons.sports_esports_outlined,
                size: 30, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Text(
            'لا توجد ألعاب متاحة حالياً',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'جميع الألعاب مخفية أو لم تُضف بعد. أضف لعبة من لوحة التحكم لتظهر هنا.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onOpenAdmin,
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: const Text('فتح لوحة التحكم'),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final activeCount = game.activePackages.length;
    final start = game.startingPrice;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side:
              BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                GameAvatar(game: game, size: 60),
                const SizedBox(width: 14),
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
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          InfoPill(
                            icon: Icons.inventory_2_outlined,
                            label: activeCount == 0
                                ? 'لا توجد باقات متاحة'
                                : '$activeCount باقات',
                          ),
                          if (start != null)
                            InfoPill(
                              icon: Icons.sell_outlined,
                              label: 'يبدأ من ${formatSdg(start)}',
                              background: scheme.primaryContainer,
                              foreground: scheme.onPrimaryContainer,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_left_rounded,
                    color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodsSummary extends StatelessWidget {
  const _PaymentMethodsSummary({required this.controller});

  final StoreController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accounts = controller.paymentAccounts;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final account in accounts)
          InfoPill(
            icon: account.enabled ? account.method.icon : Icons.block_rounded,
            label: account.enabled
                ? account.method.label
                : '${account.method.label} (غير متاح)',
            background: account.enabled
                ? scheme.secondaryContainer
                : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            foreground: account.enabled
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
          ),
      ],
    );
  }
}

class _HowItWorksCard extends StatelessWidget {
  const _HowItWorksCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const steps = [
      (
        icon: Icons.sports_esports_outlined,
        title: 'اختر اللعبة والباقة',
        body: 'تصفح فري فاير أو ببجي واختر الباقة المناسبة لك.',
      ),
      (
        icon: Icons.account_balance_wallet_outlined,
        title: 'أدخل الآي دي وادفع',
        body: 'أدخل آي دي اللاعب وحوّل المبلغ عبر طريقة الدفع المفضلة.',
      ),
      (
        icon: Icons.bolt_rounded,
        title: 'استلم الشحن',
        body: 'نراجع الدفع ونشحن حسابك مباشرة، وتتابع الحالة من طلباتي.',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(steps[i].icon,
                      size: 20, color: scheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. ${steps[i].title}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        steps[i].body,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
