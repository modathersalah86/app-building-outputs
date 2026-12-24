import 'package:flutter/material.dart';

import 'models.dart';

class StoreController extends ChangeNotifier {
  StoreController() {
    _seed();
  }

  final List<Game> games = [];
  final List<TopUpOrder> orders = [];
  final List<PaymentAccount> paymentAccounts = [];
  int _orderSeq = 1051;
  int _idSeq = 100;

  void _seed() {
    final now = DateTime.now();

    games.addAll([
      Game(
        id: 'free_fire',
        name: 'فري فاير',
        subtitle: 'شحن جواهر فري فاير',
        icon: Icons.local_fire_department_rounded,
        accentValue: 0xFFE8590C,
        currencyIcon: Icons.diamond_rounded,
        playerFieldLabel: 'آي دي اللاعب',
        playerFieldHint: 'مثال: 123456789',
        packages: [
          GamePackage(id: 'ff_100', title: '100 جوهرة', price: 1500),
          GamePackage(
            id: 'ff_310',
            title: '310 جوهرة',
            price: 3800,
            bonus: 'مكافأة +10',
          ),
          GamePackage(
            id: 'ff_520',
            title: '520 جوهرة',
            price: 6500,
            bonus: 'مكافأة +20',
          ),
          GamePackage(
            id: 'ff_1060',
            title: '1,060 جوهرة',
            price: 12000,
            bonus: 'مكافأة +60',
          ),
          GamePackage(
            id: 'ff_2180',
            title: '2,180 جوهرة',
            price: 24000,
            bonus: 'مكافأة +130',
          ),
        ],
      ),
      Game(
        id: 'pubg',
        name: 'ببجي موبايل',
        subtitle: 'شحن شدات ببجي (UC)',
        icon: Icons.gps_fixed_rounded,
        accentValue: 0xFFD99A00,
        currencyIcon: Icons.military_tech_rounded,
        playerFieldLabel: 'آي دي اللاعب',
        playerFieldHint: 'مثال: 512904881',
        packages: [
          GamePackage(id: 'pubg_60', title: '60 شدة (UC)', price: 1200),
          GamePackage(
            id: 'pubg_325',
            title: '325 شدة (UC)',
            price: 5500,
            bonus: 'مكافأة +25',
          ),
          GamePackage(
            id: 'pubg_660',
            title: '660 شدة (UC)',
            price: 11000,
            bonus: 'مكافأة +60',
          ),
          GamePackage(
            id: 'pubg_1800',
            title: '1,800 شدة (UC)',
            price: 28000,
            bonus: 'مكافأة +180',
          ),
          GamePackage(
            id: 'pubg_3850',
            title: '3,850 شدة (UC)',
            price: 55000,
            bonus: 'مكافأة +400',
          ),
        ],
      ),
    ]);

    paymentAccounts.addAll([
      PaymentAccount(
        method: PaymentMethod.ocash,
        accountNumber: '0912345678',
        accountName: 'GameTopUp Sudan',
      ),
      PaymentAccount(
        method: PaymentMethod.mycash,
        accountNumber: '0923456789',
        accountName: 'GameTopUp Sudan',
      ),
      PaymentAccount(
        method: PaymentMethod.bankak,
        accountNumber: '1234567890',
        accountName: 'GameTopUp Sudan',
      ),
    ]);

    final freeFire = games.first;
    final pubg = games[1];

    orders.addAll([
      TopUpOrder(
        id: 'GT-1050',
        gameId: freeFire.id,
        gameName: freeFire.name,
        gameIcon: freeFire.icon,
        gameAccentValue: freeFire.accentValue,
        packageTitle: '100 جوهرة',
        price: 1500,
        playerId: '884120337',
        method: PaymentMethod.mycash,
        status: OrderStatus.awaitingPayment,
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      TopUpOrder(
        id: 'GT-1049',
        gameId: pubg.id,
        gameName: pubg.name,
        gameIcon: pubg.icon,
        gameAccentValue: pubg.accentValue,
        packageTitle: '325 شدة (UC)',
        price: 5500,
        playerId: '512904881',
        method: PaymentMethod.bankak,
        status: OrderStatus.underReview,
        createdAt: now.subtract(const Duration(hours: 3)),
        paymentRef: 'BK-2210',
      ),
      TopUpOrder(
        id: 'GT-1048',
        gameId: freeFire.id,
        gameName: freeFire.name,
        gameIcon: freeFire.icon,
        gameAccentValue: freeFire.accentValue,
        packageTitle: '520 جوهرة',
        price: 6500,
        playerId: '128394057',
        method: PaymentMethod.ocash,
        status: OrderStatus.completed,
        createdAt: now.subtract(const Duration(days: 2, hours: 1)),
        paymentRef: 'OC-778812',
      ),
    ]);
  }

  Game? gameById(String id) {
    for (final game in games) {
      if (game.id == id) return game;
    }
    return null;
  }

  PaymentAccount? accountFor(PaymentMethod method) {
    for (final account in paymentAccounts) {
      if (account.method == method) return account;
    }
    return null;
  }

  List<Game> get activeGames =>
      games.where((g) => g.active).toList(growable: false);

  List<PaymentAccount> get enabledAccounts =>
      paymentAccounts.where((a) => a.enabled).toList(growable: false);

  int get activeOrdersCount => orders.where((o) => o.status.isActive).length;

  int get reviewCount =>
      orders.where((o) => o.status == OrderStatus.underReview).length;

  int get awaitingPaymentCount =>
      orders.where((o) => o.status == OrderStatus.awaitingPayment).length;

  int get completedCount =>
      orders.where((o) => o.status == OrderStatus.completed).length;

  int get rejectedCount =>
      orders.where((o) => o.status == OrderStatus.rejected).length;

  int get revenue => orders
      .where((o) => o.status == OrderStatus.completed)
      .fold(0, (sum, o) => sum + o.price);

  int countOrders(OrderStatus status) =>
      orders.where((o) => o.status == status).length;

  TopUpOrder? orderById(String id) {
    for (final order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Game addGame({
    required String name,
    required String subtitle,
    required int accentValue,
    required String playerFieldLabel,
    required String playerFieldHint,
    bool active = true,
  }) {
    final game = Game(
      id: 'game_${_idSeq++}',
      name: name,
      subtitle: subtitle,
      icon: Icons.sports_esports_rounded,
      accentValue: accentValue,
      currencyIcon: Icons.toll_rounded,
      playerFieldLabel: playerFieldLabel,
      playerFieldHint: playerFieldHint,
      active: active,
    );
    games.insert(0, game);
    notifyListeners();
    return game;
  }

  void updateGame(
    String gameId, {
    required String name,
    required String subtitle,
    required int accentValue,
    required String playerFieldLabel,
    required String playerFieldHint,
    required bool active,
  }) {
    final game = gameById(gameId);
    if (game == null) return;
    game
      ..name = name
      ..subtitle = subtitle
      ..accentValue = accentValue
      ..playerFieldLabel = playerFieldLabel
      ..playerFieldHint = playerFieldHint
      ..active = active;
    notifyListeners();
  }

  void setGameActive(String gameId, bool active) {
    final game = gameById(gameId);
    if (game == null) return;
    game.active = active;
    notifyListeners();
  }

  void deleteGame(String gameId) {
    games.removeWhere((g) => g.id == gameId);
    notifyListeners();
  }

  void addPackage(
    String gameId, {
    required String title,
    required int price,
    String? bonus,
    bool enabled = true,
  }) {
    final game = gameById(gameId);
    if (game == null) return;
    game.packages.add(
      GamePackage(
        id: 'pkg_${_idSeq++}',
        title: title,
        price: price,
        bonus: bonus,
        enabled: enabled,
      ),
    );
    notifyListeners();
  }

  void updatePackage(
    String gameId,
    String packageId, {
    required String title,
    required int price,
    String? bonus,
    required bool enabled,
  }) {
    final game = gameById(gameId);
    if (game == null) return;
    for (final pkg in game.packages) {
      if (pkg.id == packageId) {
        pkg
          ..title = title
          ..price = price
          ..bonus = bonus
          ..enabled = enabled;
        break;
      }
    }
    notifyListeners();
  }

  void setPackageEnabled(String gameId, String packageId, bool enabled) {
    final game = gameById(gameId);
    if (game == null) return;
    for (final pkg in game.packages) {
      if (pkg.id == packageId) {
        pkg.enabled = enabled;
        break;
      }
    }
    notifyListeners();
  }

  void deletePackage(String gameId, String packageId) {
    final game = gameById(gameId);
    if (game == null) return;
    game.packages.removeWhere((p) => p.id == packageId);
    notifyListeners();
  }

  TopUpOrder? placeOrder({
    required Game game,
    required GamePackage package,
    required String playerId,
    required PaymentMethod method,
    String? paymentRef,
  }) {
    final ref = paymentRef?.trim();
    final hasRef = ref != null && ref.isNotEmpty;
    final order = TopUpOrder(
      id: 'GT-${_orderSeq++}',
      gameId: game.id,
      gameName: game.name,
      gameIcon: game.icon,
      gameAccentValue: game.accentValue,
      packageTitle: package.title,
      price: package.price,
      playerId: playerId.trim(),
      method: method,
      status: hasRef ? OrderStatus.underReview : OrderStatus.awaitingPayment,
      createdAt: DateTime.now(),
      paymentRef: hasRef ? ref : null,
    );
    orders.insert(0, order);
    notifyListeners();
    return order;
  }

  void submitPayment(String orderId, String? reference) {
    final order = orderById(orderId);
    if (order == null) return;
    final ref = reference?.trim();
    order
      ..status = OrderStatus.underReview
      ..paymentRef = (ref == null || ref.isEmpty) ? 'تأكيد يدوي' : ref;
    notifyListeners();
  }

  void markPaidByAdmin(String orderId) {
    final order = orderById(orderId);
    if (order == null) return;
    order
      ..status = OrderStatus.underReview
      ..paymentRef ??= 'تأكيد من الإدارة';
    notifyListeners();
  }

  void completeOrder(String orderId) {
    final order = orderById(orderId);
    if (order == null) return;
    order.status = OrderStatus.completed;
    notifyListeners();
  }

  void rejectOrder(String orderId) {
    final order = orderById(orderId);
    if (order == null) return;
    order.status = OrderStatus.rejected;
    notifyListeners();
  }

  void reopenOrder(String orderId) {
    final order = orderById(orderId);
    if (order == null) return;
    order.status = OrderStatus.underReview;
    notifyListeners();
  }

  void updateAccount(
    PaymentMethod method, {
    String? accountNumber,
    String? accountName,
    bool? enabled,
  }) {
    final account = accountFor(method);
    if (account == null) return;
    if (accountNumber != null) account.accountNumber = accountNumber.trim();
    if (accountName != null) account.accountName = accountName.trim();
    if (enabled != null) account.enabled = enabled;
    notifyListeners();
  }
}
