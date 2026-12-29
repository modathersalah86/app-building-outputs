import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 64,
    this.elevated = true,
  });

  final double size;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: kBrandGradient,
          borderRadius: BorderRadius.circular(size * 0.32),
          boxShadow: elevated
              ? [
                  BoxShadow(
                    color: kBrandIndigo.withValues(alpha: 0.28),
                    blurRadius: size * 0.4,
                    offset: Offset(0, size * 0.14),
                  ),
                ]
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.sports_esports_rounded,
              color: Colors.white,
              size: size * 0.54,
            ),
            Positioned(
              top: size * 0.17,
              left: size * 0.19,
              child: Icon(
                Icons.auto_awesome_rounded,
                color: kBrandGold,
                size: size * 0.22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension OrderStatusPresentation on OrderStatus {
  String get label => switch (this) {
        OrderStatus.pending => 'بانتظار الموافقة',
        OrderStatus.approved => 'تمت الموافقة',
        OrderStatus.rejected => 'مرفوض',
      };

  IconData get icon => switch (this) {
        OrderStatus.pending => Icons.hourglass_top_rounded,
        OrderStatus.approved => Icons.check_circle_rounded,
        OrderStatus.rejected => Icons.cancel_rounded,
      };
}

Color orderStatusForeground(BuildContext context, OrderStatus status) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return switch (status) {
    OrderStatus.pending => context.warningColor,
    OrderStatus.approved => context.successColor,
    OrderStatus.rejected => scheme.onErrorContainer,
  };
}

Color orderStatusBackground(BuildContext context, OrderStatus status) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return switch (status) {
    OrderStatus.pending => context.warningContainerColor,
    OrderStatus.approved => context.successContainerColor,
    OrderStatus.rejected => scheme.errorContainer,
  };
}

IconData paymentMethodIcon(PaymentMethod method) => switch (method) {
      PaymentMethod.fawry => Icons.receipt_long_rounded,
      PaymentMethod.mycash => Icons.account_balance_wallet_rounded,
    };

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final Color foreground = orderStatusForeground(context, status);
    final Color background = orderStatusBackground(context, status);
    return Semantics(
      label: 'حالة الطلب: ${status.label}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: 16, color: foreground),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                status.label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentMethodLabel extends StatelessWidget {
  const PaymentMethodLabel({super.key, required this.method});

  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            paymentMethodIcon(method),
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            method.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

const List<List<Color>> _artworkPalettes = [
  [Color(0xFF5B4BD6), Color(0xFF9B7BFF)],
  [Color(0xFF00897B), Color(0xFF4DD0C4)],
  [Color(0xFFE05A2B), Color(0xFFFFA726)],
  [Color(0xFFC2185B), Color(0xFFFF7AA2)],
  [Color(0xFF1565C0), Color(0xFF64B5F6)],
];

class ServiceArtwork extends StatelessWidget {
  const ServiceArtwork({
    super.key,
    required this.service,
    this.size = 72,
    this.radius = 18,
  });

  final Service service;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _ArtworkFallback(service: service, size: size),
              if (isHttpsUrl(service.imageUrl))
                Image.network(
                  service.imageUrl.trim(),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : const SizedBox.shrink(),
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArtworkFallback extends StatelessWidget {
  const _ArtworkFallback({required this.service, required this.size});

  final Service service;
  final double size;

  @override
  Widget build(BuildContext context) {
    final int seed = service.id.codeUnits.fold(0, (sum, value) => sum + value) +
        service.emoji.codeUnits.fold(0, (sum, value) => sum + value);
    final List<Color> palette =
        _artworkPalettes[seed % _artworkPalettes.length];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -size * 0.2,
            right: -size * 0.18,
            child: Container(
              width: size * 0.62,
              height: size * 0.62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
          ),
          Positioned(
            bottom: -size * 0.2,
            left: -size * 0.14,
            child: Container(
              width: size * 0.52,
              height: size * 0.52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Center(
            child: Text(
              service.emoji,
              style: TextStyle(fontSize: size * 0.42, height: 1.1),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing!,
        ],
      ],
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 38,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: onAction,
              icon: Icon(actionIcon ?? Icons.auto_awesome_rounded),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class DottedDivider extends StatelessWidget {
  const DottedDivider({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      width: double.infinity,
      child: CustomPaint(painter: _DottedDividerPainter(color: color)),
    );
  }
}

class _DottedDividerPainter extends CustomPainter {
  const _DottedDividerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final double centerY = size.height / 2;
    for (double x = 2; x < size.width; x += 9) {
      canvas.drawCircle(Offset(x, centerY), 1.3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DottedDividerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class ReceiptPreview extends StatelessWidget {
  const ReceiptPreview({
    super.key,
    required this.receipt,
    required this.method,
    required this.amount,
    required this.serviceTitle,
    this.orderId,
    this.padding = const EdgeInsets.all(20),
  });

  final ReceiptAttachment receipt;
  final PaymentMethod method;
  final double amount;
  final String serviceTitle;
  final String? orderId;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (receipt.hasRemoteImage) {
      return _RemoteReceipt(receipt: receipt);
    }
    return _GeneratedReceipt(
      receipt: receipt,
      method: method,
      amount: amount,
      serviceTitle: serviceTitle,
      orderId: orderId,
      padding: padding,
    );
  }
}

class _GeneratedReceipt extends StatelessWidget {
  const _GeneratedReceipt({
    required this.receipt,
    required this.method,
    required this.amount,
    required this.serviceTitle,
    required this.orderId,
    required this.padding,
  });

  final ReceiptAttachment receipt;
  final PaymentMethod method;
  final double amount;
  final String serviceTitle;
  final String? orderId;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String reference = receipt.reference.trim().isEmpty
        ? 'غير محدد'
        : receipt.reference.trim();
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kPaperBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(size: 38, elevated: false),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ميتسوكي ستور',
                      style: textTheme.titleMedium?.copyWith(
                        color: kPaperInk,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'إيصال تحويل إلكتروني',
                      style: textTheme.labelSmall?.copyWith(
                        color: kPaperMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: kBrandIndigo.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'إيصال',
                  style: textTheme.labelSmall?.copyWith(
                    color: kBrandIndigo,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const DottedDivider(color: kPaperBorder),
          const SizedBox(height: 12),
          _ReceiptRow(label: 'الخدمة', value: serviceTitle),
          _ReceiptRow(label: 'طريقة الدفع', value: method.label),
          _ReceiptRow(
            label: 'المبلغ',
            value: formatEGP(amount),
            emphasize: true,
          ),
          _ReceiptRow(
            label: 'الرقم المرجعي',
            value: reference,
            ltr: true,
          ),
          if (orderId != null)
            _ReceiptRow(label: 'رقم الطلب', value: orderId!, ltr: true),
          const SizedBox(height: 12),
          const DottedDivider(color: kPaperBorder),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: kPaperMuted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'يراجع فريق ميتسوكي ستور هذا الإيصال قبل اعتماد الطلب.',
                  style: textTheme.bodySmall?.copyWith(
                    color: kPaperMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.ltr = false,
  });

  final String label;
  final String value;
  final bool emphasize;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: kPaperMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
              style: emphasize
                  ? textTheme.titleMedium?.copyWith(
                      color: kPaperInk,
                      fontWeight: FontWeight.w800,
                    )
                  : textTheme.bodyMedium?.copyWith(
                      color: kPaperInk,
                      fontWeight: FontWeight.w700,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemoteReceipt extends StatelessWidget {
  const _RemoteReceipt({required this.receipt});

  final ReceiptAttachment receipt;

  void _openViewer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptImageViewerScreen(
          imageUrl: receipt.imageUrl!.trim(),
          title: 'إشعار التحويل • ${receipt.reference}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Material(
            color: kPaper,
            child: InkWell(
              onTap: () => _openViewer(context),
              child: SizedBox(
                height: 230,
                width: double.infinity,
                child: Image.network(
                  receipt.imageUrl!.trim(),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) {
                      return child;
                    }
                    return _ReceiptLoading(receipt: receipt);
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return _ReceiptLoadError(receipt: receipt);
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.zoom_out_map_rounded,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'اضغط على الصورة لعرضها بحجم كامل',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReceiptLoading extends StatelessWidget {
  const _ReceiptLoading({required this.receipt});

  final ReceiptAttachment receipt;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: kPaper,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: kBrandIndigo,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'جارٍ تحميل صورة الإشعار...',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kPaperMuted,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                receipt.reference,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: kPaperMuted,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptLoadError extends StatelessWidget {
  const _ReceiptLoadError({required this.receipt});

  final ReceiptAttachment receipt;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      color: kPaper,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.broken_image_outlined,
                size: 40,
                color: kPaperMuted,
              ),
              const SizedBox(height: 10),
              Text(
                'تعذّر تحميل صورة الإشعار',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  color: kPaperInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'اضغط لإعادة المحاولة من خلال عارض الصور.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: kPaperMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReceiptImageViewerScreen extends StatefulWidget {
  const ReceiptImageViewerScreen({
    super.key,
    required this.imageUrl,
    required this.title,
  });

  final String imageUrl;
  final String title;

  @override
  State<ReceiptImageViewerScreen> createState() =>
      _ReceiptImageViewerScreenState();
}

class _ReceiptImageViewerScreenState extends State<ReceiptImageViewerScreen> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        scrolledUnderElevation: 0,
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Image.network(
              widget.imageUrl,
              key: ValueKey<int>(_attempt),
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white70),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white70,
                          size: 56,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'تعذّر تحميل صورة الإشعار',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'تأكد من الرابط أو حاول مرة أخرى.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 20),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                          ),
                          onPressed: () => setState(() => _attempt++),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
