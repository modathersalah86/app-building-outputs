import 'package:flutter/widgets.dart';

import 'models.dart';

class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({
    super.key,
    required AppStore store,
    required super.child,
  }) : super(notifier: store);

  static AppStore of(BuildContext context, {bool listen = true}) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<StoreScope>()
        : context.getInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope is missing above this context.');
    return scope!.notifier!;
  }
}

class AppStore extends ChangeNotifier {
  AppStore() : _services = List<Service>.from(_seedServices);

  final List<AppUser> _users = [];
  final List<Service> _services;
  final List<Order> _orders = [];

  AppUser? _currentUser;
  int _userCounter = 0;
  int _serviceCounter = 100;
  int _orderCounter = 1000;

  AppUser? get currentUser => _currentUser;
  List<AppUser> get users => List.unmodifiable(_users);
  List<Service> get services => List.unmodifiable(_services);
  List<Order> get orders => List.unmodifiable(_orders);

  int get pendingOrdersCount =>
      _orders.where((order) => order.status == OrderStatus.pending).length;
  int get approvedOrdersCount =>
      _orders.where((order) => order.status == OrderStatus.approved).length;
  double get approvedRevenue => _orders
      .where((order) => order.status == OrderStatus.approved)
      .fold(0, (total, order) => total + order.amount);

  List<Order> ordersForUser(String userId) =>
      _orders.where((order) => order.userId == userId).toList();

  Order? orderById(String id) {
    for (final order in _orders) {
      if (order.id == id) {
        return order;
      }
    }
    return null;
  }

  String? register({
    required String name,
    required String email,
    required String password,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();

    if (cleanName.length < 3) {
      return 'أدخل اسماً مكوّناً من 3 أحرف على الأقل.';
    }
    if (!_isEmail(cleanEmail)) {
      return 'تحقق من صيغة البريد الإلكتروني.';
    }
    if (cleanPassword.length < 6) {
      return 'كلمة المرور يجب ألا تقل عن 6 أحرف.';
    }
    if (_users.any((user) => user.email == cleanEmail)) {
      return 'هذا البريد مسجّل بالفعل. يمكنك تسجيل الدخول به.';
    }

    final user = AppUser(
      id: 'u-${++_userCounter}',
      name: cleanName,
      email: cleanEmail,
      password: cleanPassword,
      role: cleanEmail.endsWith(kAdminEmailDomain)
          ? UserRole.admin
          : UserRole.shopper,
    );
    _users.add(user);
    _currentUser = user;
    notifyListeners();
    return null;
  }

  String? login({required String email, required String password}) {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPassword = password.trim();
    for (final user in _users) {
      if (user.email == cleanEmail && user.password == cleanPassword) {
        _currentUser = user;
        notifyListeners();
        return null;
      }
    }
    return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  Service addService({
    required String title,
    required String category,
    required String description,
    required double price,
    required String emoji,
    required String imageUrl,
  }) {
    final service = Service(
      id: 's-${++_serviceCounter}',
      title: title.trim(),
      category: category,
      description: description.trim(),
      price: price,
      emoji: emoji,
      imageUrl: imageUrl.trim(),
    );
    _services.insert(0, service);
    notifyListeners();
    return service;
  }

  void updateService(Service service) {
    final index = _services.indexWhere((item) => item.id == service.id);
    if (index == -1) {
      return;
    }
    _services[index] = service;
    notifyListeners();
  }

  void deleteService(String id) {
    _services.removeWhere((service) => service.id == id);
    notifyListeners();
  }

  Order createOrder({
    required Service service,
    required PaymentMethod paymentMethod,
    required ReceiptAttachment receipt,
  }) {
    final user = _currentUser;
    if (user == null || user.isAdmin) {
      throw StateError('Only signed-in shoppers can place an order.');
    }
    final order = Order(
      id: 'MS-${++_orderCounter}',
      userId: user.id,
      customerName: user.name,
      customerEmail: user.email,
      service: service,
      paymentMethod: paymentMethod,
      receipt: receipt,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
    );
    _orders.insert(0, order);
    notifyListeners();
    return order;
  }

  void approveOrder(String id) {
    _updateOrder(
      id,
      (order) => order.copyWith(
        status: OrderStatus.approved,
        reviewedAt: DateTime.now(),
        adminNote: '',
      ),
    );
  }

  void rejectOrder(String id, String note) {
    final cleanNote = note.trim();
    _updateOrder(
      id,
      (order) => order.copyWith(
        status: OrderStatus.rejected,
        reviewedAt: DateTime.now(),
        adminNote: cleanNote.isEmpty
            ? 'لم يتم تأكيد عملية التحويل المرفقة.'
            : cleanNote,
      ),
    );
  }

  void _updateOrder(String id, Order Function(Order order) update) {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index == -1) {
      return;
    }
    _orders[index] = update(_orders[index]);
    notifyListeners();
  }

  static bool _isEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }
}

const List<Service> _seedServices = [
  Service(
    id: 'seed-1',
    title: 'شدات ببجي موبايل',
    category: 'شحن ألعاب',
    description: 'شحن فوري لشدات PUBG Mobile مباشرة إلى حسابك بعد تأكيد الطلب.',
    price: 120,
    emoji: '🎮',
  ),
  Service(
    id: 'seed-2',
    title: 'فورتنايت - 1000 V-Bucks',
    category: 'شحن ألعاب',
    description:
        '1000 V-Bucks لحسابك على فورتنايت مع متابعة كاملة حتى الإضافة.',
    price: 260,
    emoji: '🕹️',
  ),
  Service(
    id: 'seed-3',
    title: 'USDT - 10 دولار',
    category: 'USDT',
    description: 'تحويل 10 USDT عبر شبكة TRC20 إلى محفظتك بعد مراجعة الإشعار.',
    price: 515,
    emoji: '🪙',
  ),
  Service(
    id: 'seed-4',
    title: 'اشتراك نتفليكس - شهر',
    category: 'اشتراكات',
    description: 'اشتراك شهر واحد بجودة عالية، يُفعّل خلال ساعات من الموافقة.',
    price: 180,
    emoji: '🎬',
  ),
  Service(
    id: 'seed-5',
    title: 'بطاقة جوجل بلاي - 10 دولار',
    category: 'بطاقات رقمية',
    description: 'كود بطاقة رقمية بقيمة 10 دولار يُرسل بعد اعتماد عملية الدفع.',
    price: 490,
    emoji: '🎁',
  ),
  Service(
    id: 'seed-6',
    title: 'اشتراك سبوتيفاي - شهر',
    category: 'اشتراكات',
    description: 'تفعيل اشتراك سبوتيفاي بريميوم لمدة شهر كامل على حسابك.',
    price: 160,
    emoji: '🎧',
  ),
  Service(
    id: 'seed-7',
    title: 'جواهر فري فاير - 100 جوهرة',
    category: 'شحن ألعاب',
    description: 'شحن 100 جوهرة إلى حساب Free Fire الخاص بك خلال وقت قصير.',
    price: 95,
    emoji: '💎',
  ),
];
