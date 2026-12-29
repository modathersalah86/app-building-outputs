import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/profile_page.dart';
import 'order_flow.dart';
import 'orders_page.dart';

class ShopShell extends StatefulWidget {
  const ShopShell({super.key});

  @override
  State<ShopShell> createState() => _ShopShellState();
}

class _ShopShellState extends State<ShopShell> {
  int _index = 0;

  void _selectTab(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final AppUser? user = store.currentUser;
    final int pending = user == null
        ? 0
        : store
            .ordersForUser(user.id)
            .where((order) => order.status == OrderStatus.pending)
            .length;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          StorePage(
            onShowOrders: () => _selectTab(1),
            onShowProfile: () => _selectTab(2),
          ),
          OrdersPage(onBrowse: () => _selectTab(0)),
          const ProfilePage(admin: false),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'المتجر',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: pending,
              isLabelVisible: pending > 0,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge.count(
              count: pending,
              isLabelVisible: pending > 0,
              child: const Icon(Icons.receipt_long_rounded),
            ),
            label: 'طلباتي',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

class StorePage extends StatefulWidget {
  const StorePage({
    super.key,
    required this.onShowOrders,
    required this.onShowProfile,
  });

  final VoidCallback onShowOrders;
  final VoidCallback onShowProfile;

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _category = kAllCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    FocusScope.of(context).unfocus();
    _searchController.clear();
    setState(() {
      _query = '';
      _category = kAllCategory;
    });
  }

  Future<void> _openOrder(Service service) async {
    final bool? placed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => OrderScreen(service: service)),
    );
    if (placed == true && mounted) {
      widget.onShowOrders();
    }
  }

  List<Service> _visibleServices(AppStore store) {
    final String query = _query.trim().toLowerCase();
    return store.services.where((service) {
      if (!service.isActive) {
        return false;
      }
      if (_category != kAllCategory && service.category != _category) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return service.title.toLowerCase().contains(query) ||
          service.description.toLowerCase().contains(query) ||
          service.category.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final List<Service> activeServices =
        store.services.where((service) => service.isActive).toList();
    final List<Service> visible = _visibleServices(store);
    final String? initial =
        store.currentUser == null ? null : initialOf(store.currentUser!.name);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ميتسوكي ستور',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              'وجهتك الرقمية بلمسة واحدة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'حسابي',
            onPressed: widget.onShowProfile,
            icon: CircleAvatar(
              radius: 18,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                initial ?? 'م',
                style: textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              _StoreHero(isDark: theme.brightness == Brightness.dark),
              const SizedBox(height: 18),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'ابحث عن شحن ألعاب، USDT، اشتراك...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'مسح البحث',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final String category in [
                      kAllCategory,
                      ...kServiceCategories,
                    ])
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _category == category,
                          onSelected: (selected) {
                            if (!selected) {
                              return;
                            }
                            HapticFeedback.selectionClick();
                            setState(() => _category = category);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionHeader(
                title: _category == kAllCategory ? 'كل الخدمات' : _category,
                subtitle: activeServices.isEmpty
                    ? null
                    : 'اختر خدمتك وادفع بأمان عبر فوري أو ماي كاشي.',
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${visible.length} خدمة',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (activeServices.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: AppEmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'المتجر قيد التجهيز',
                    message:
                        'لم تُضف أي خدمة بعد. ستظهر الخدمات الجديدة هنا فور نشرها.',
                  ),
                )
              else if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'لا توجد نتائج مطابقة',
                    message: 'جرّب كلمة بحث أخرى أو اختر تصنيفاً مختلفاً.',
                    actionLabel: 'مسح البحث والفلاتر',
                    actionIcon: Icons.filter_alt_off_rounded,
                    onAction: _resetFilters,
                  ),
                )
              else
                for (final Service service in visible)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ServiceCard(
                      service: service,
                      onOrder: () => _openOrder(service),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreHero extends StatelessWidget {
  const _StoreHero({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark ? kHeroGradientDark : kHeroGradientLight,
        ),
        child: Stack(
          children: [
            Positioned(
              left: -30,
              bottom: -38,
              child: ExcludeSemantics(
                child: Transform.rotate(
                  angle: -0.22,
                  child: Icon(
                    Icons.sports_esports_rounded,
                    size: 168,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 118,
              top: -24,
              child: ExcludeSemantics(
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 82,
                  color: kBrandGold.withValues(alpha: 0.14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          size: 16,
                          color: kBrandGold,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'شحن سريع وموثوق',
                            style: textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'عالَمك الرقمي\nفي مكان واحد',
                    style: textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'شحن ألعاب، عملات USDT، واشتراكات مميزة بخطوات بسيطة.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeroPill(emoji: '🎮', label: 'شحن ألعاب'),
                      _HeroPill(emoji: '🪙', label: 'USDT'),
                      _HeroPill(emoji: '🎬', label: 'اشتراكات'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.emoji, required this.label});

  final String emoji;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14, height: 1)),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onOrder});

  final Service service;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    return Card(
      child: InkWell(
        onTap: onOrder,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ServiceArtwork(service: service, size: 76, radius: 18),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.category,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      service.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'السعر',
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              formatEGP(service.price),
                              style: textTheme.titleMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 46),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          onPressed: onOrder,
                          icon:
                              const Icon(Icons.shopping_bag_outlined, size: 18),
                          label: const Text('اطلب'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
