import 'package:flutter/material.dart';

enum PaymentMethod { ocash, mycash, bankak }

extension PaymentMethodInfo on PaymentMethod {
  String get label => switch (this) {
        PaymentMethod.ocash => 'أوكاش',
        PaymentMethod.mycash => 'ماي كاشي',
        PaymentMethod.bankak => 'بنكك',
      };

  String get description => switch (this) {
        PaymentMethod.ocash => 'محفظة إلكترونية',
        PaymentMethod.mycash => 'محفظة إلكترونية',
        PaymentMethod.bankak => 'تطبيق بنكك',
      };

  IconData get icon => switch (this) {
        PaymentMethod.ocash => Icons.account_balance_wallet_rounded,
        PaymentMethod.mycash => Icons.payments_rounded,
        PaymentMethod.bankak => Icons.account_balance_rounded,
      };
}

enum OrderStatus { awaitingPayment, underReview, completed, rejected }

extension OrderStatusInfo on OrderStatus {
  String get label => switch (this) {
        OrderStatus.awaitingPayment => 'بانتظار الدفع',
        OrderStatus.underReview => 'قيد المراجعة',
        OrderStatus.completed => 'مكتمل',
        OrderStatus.rejected => 'مرفوض',
      };

  IconData get icon => switch (this) {
        OrderStatus.awaitingPayment => Icons.hourglass_empty_rounded,
        OrderStatus.underReview => Icons.manage_search_rounded,
        OrderStatus.completed => Icons.check_circle_rounded,
        OrderStatus.rejected => Icons.cancel_rounded,
      };

  bool get isActive =>
      this == OrderStatus.awaitingPayment || this == OrderStatus.underReview;

  ({Color background, Color foreground}) colors(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    switch (this) {
      case OrderStatus.awaitingPayment:
        return dark
            ? (
                background: const Color(0xFF4A3500),
                foreground: const Color(0xFFFFD98E)
              )
            : (
                background: const Color(0xFFFFF0D6),
                foreground: const Color(0xFF7A4B00)
              );
      case OrderStatus.underReview:
        return (
          background: scheme.primaryContainer,
          foreground: scheme.onPrimaryContainer,
        );
      case OrderStatus.completed:
        return dark
            ? (
                background: const Color(0xFF123D27),
                foreground: const Color(0xFF8BE8B3)
              )
            : (
                background: const Color(0xFFD9F5E4),
                foreground: const Color(0xFF0E5A34)
              );
      case OrderStatus.rejected:
        return (
          background: scheme.errorContainer,
          foreground: scheme.onErrorContainer,
        );
    }
  }
}

class GamePackage {
  GamePackage({
    required this.id,
    required this.title,
    required this.price,
    this.bonus,
    this.enabled = true,
  });

  final String id;
  String title;
  int price;
  String? bonus;
  bool enabled;
}

class Game {
  Game({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.accentValue,
    required this.currencyIcon,
    this.playerFieldLabel = 'آي دي اللاعب',
    this.playerFieldHint = 'أدخل الآي دي الخاص بك',
    this.active = true,
    List<GamePackage>? packages,
  }) : packages = packages ?? [];

  final String id;
  String name;
  String subtitle;
  IconData icon;
  int accentValue;
  IconData currencyIcon;
  String playerFieldLabel;
  String playerFieldHint;
  bool active;
  final List<GamePackage> packages;

  Color get accent => Color(accentValue);

  List<GamePackage> get activePackages =>
      packages.where((p) => p.enabled).toList(growable: false);

  int? get startingPrice {
    int? lowest;
    for (final p in activePackages) {
      if (lowest == null || p.price < lowest) lowest = p.price;
    }
    return lowest;
  }
}

class PaymentAccount {
  PaymentAccount({
    required this.method,
    required this.accountNumber,
    required this.accountName,
    this.enabled = true,
  });

  final PaymentMethod method;
  String accountNumber;
  String accountName;
  bool enabled;
}

class TopUpOrder {
  TopUpOrder({
    required this.id,
    required this.gameId,
    required this.gameName,
    required this.gameIcon,
    required this.gameAccentValue,
    required this.packageTitle,
    required this.price,
    required this.playerId,
    required this.method,
    required this.status,
    required this.createdAt,
    this.paymentRef,
  });

  final String id;
  final String gameId;
  final String gameName;
  final IconData gameIcon;
  final int gameAccentValue;
  final String packageTitle;
  final int price;
  final String playerId;
  final PaymentMethod method;
  OrderStatus status;
  final DateTime createdAt;
  String? paymentRef;

  Color get gameAccent => Color(gameAccentValue);
}

String formatAmount(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}$buffer';
}

String formatSdg(int value) => '${formatAmount(value)} ج.س';

String formatDateTime(DateTime dt) {
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour < 12 ? 'ص' : 'م';
  return '${dt.day}/${dt.month}/${dt.year} • $hour12:$minute $period';
}
