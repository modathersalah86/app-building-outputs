enum UserRole { shopper, admin }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
}

const String kAdminEmailDomain = '@mitsuki.store';
const String kAllCategory = 'الكل';

const List<String> kServiceCategories = [
  'شحن ألعاب',
  'USDT',
  'اشتراكات',
  'بطاقات رقمية',
  'أخرى',
];

const List<String> kServiceEmojis = [
  '🎮',
  '🕹️',
  '💎',
  '🪙',
  '💵',
  '🎬',
  '🎧',
  '📺',
  '🎁',
  '🛒',
  '⚡',
  '🚀',
];

enum PaymentMethod { fawry, mycash }

extension PaymentMethodDetails on PaymentMethod {
  String get label => switch (this) {
        PaymentMethod.fawry => 'فوري',
        PaymentMethod.mycash => 'ماي كاشي',
      };

  String get accountLabel => switch (this) {
        PaymentMethod.fawry => 'كود الخدمة',
        PaymentMethod.mycash => 'رقم المحفظة',
      };

  String get accountValue => switch (this) {
        PaymentMethod.fawry => '748392',
        PaymentMethod.mycash => '01012345678',
      };

  String get instructions => switch (this) {
        PaymentMethod.fawry =>
          'ادفع مبلغ الطلب في أي منفذ فوري باستخدام كود الخدمة ${accountValue}.',
        PaymentMethod.mycash =>
          'حوّل مبلغ الطلب إلى محفظة ماي كاشي ${accountValue} ثم أرفق إشعار التحويل.',
      };
}

class ReceiptAttachment {
  const ReceiptAttachment({
    required this.reference,
    this.imageUrl,
  });

  final String reference;
  final String? imageUrl;

  bool get hasRemoteImage => imageUrl != null && imageUrl!.trim().isNotEmpty;
}

class Service {
  const Service({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.emoji,
    this.imageUrl = '',
    this.isActive = true,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final double price;
  final String emoji;
  final String imageUrl;
  final bool isActive;

  Service copyWith({
    String? title,
    String? category,
    String? description,
    double? price,
    String? emoji,
    String? imageUrl,
    bool? isActive,
  }) {
    return Service(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      emoji: emoji ?? this.emoji,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}

enum OrderStatus { pending, approved, rejected }

class Order {
  const Order({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerEmail,
    required this.service,
    required this.paymentMethod,
    required this.receipt,
    required this.status,
    required this.createdAt,
    this.reviewedAt,
    this.adminNote = '',
  });

  final String id;
  final String userId;
  final String customerName;
  final String customerEmail;
  final Service service;
  final PaymentMethod paymentMethod;
  final ReceiptAttachment receipt;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String adminNote;

  double get amount => service.price;

  Order copyWith({
    OrderStatus? status,
    DateTime? reviewedAt,
    String? adminNote,
  }) {
    return Order(
      id: id,
      userId: userId,
      customerName: customerName,
      customerEmail: customerEmail,
      service: service,
      paymentMethod: paymentMethod,
      receipt: receipt,
      status: status ?? this.status,
      createdAt: createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      adminNote: adminNote ?? this.adminNote,
    );
  }
}
