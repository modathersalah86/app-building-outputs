import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, required this.service});

  final Service service;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  PaymentMethod _method = PaymentMethod.fawry;
  ReceiptAttachment? _receipt;
  String? _placedOrderId;

  Future<void> _attachReceipt() async {
    final ReceiptAttachment? result =
        await Navigator.of(context).push<ReceiptAttachment>(
      MaterialPageRoute<ReceiptAttachment>(
        builder: (_) => ReceiptAttachScreen(
          service: widget.service,
          method: _method,
          initial: _receipt,
        ),
      ),
    );
    if (result != null && mounted) {
      HapticFeedback.lightImpact();
      setState(() => _receipt = result);
    }
  }

  void _submit() {
    if (_receipt == null) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('أرفق صورة إشعار التحويل قبل إرسال الطلب.'),
          ),
        );
      return;
    }
    final AppStore store = StoreScope.of(context, listen: false);
    final Order order = store.createOrder(
      service: widget.service,
      paymentMethod: _method,
      receipt: _receipt!,
    );
    HapticFeedback.mediumImpact();
    setState(() => _placedOrderId = order.id);
  }

  @override
  Widget build(BuildContext context) {
    if (_placedOrderId != null) {
      return OrderSuccessScreen(orderId: _placedOrderId!);
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              _ServiceSummary(service: widget.service),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'طريقة الدفع',
                subtitle: 'اختر الطريقة الأنسب لك ثم أكمل خطوة التحويل.',
              ),
              const SizedBox(height: 12),
              for (final PaymentMethod method in PaymentMethod.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PaymentOption(
                    method: method,
                    selected: _method == method,
                    onTap: () {
                      if (_method == method) {
                        return;
                      }
                      HapticFeedback.selectionClick();
                      setState(() => _method = method);
                    },
                  ),
                ),
              const SizedBox(height: 6),
              _TransferDetails(
                method: _method,
                amount: widget.service.price,
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'إشعار التحويل',
                subtitle:
                    'لن يُعتمد الطلب إلا بعد مطابقة الإيصال من قبل فريق المتجر.',
              ),
              const SizedBox(height: 12),
              if (_receipt == null)
                _ReceiptPlaceholder(onAttach: _attachReceipt)
              else ...[
                ReceiptPreview(
                  receipt: _receipt!,
                  method: _method,
                  amount: widget.service.price,
                  serviceTitle: widget.service.title,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _attachReceipt,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('تغيير صورة الإشعار'),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.fact_check_outlined,
                      size: 20,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'يرسل الطلب إلى مسؤولي المتجر لمراجعة الإيصال، وتظهر نتيجة المراجعة في صفحة طلباتي.',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _BottomActionBar(
        child: FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.send_rounded),
          label: const Text('إرسال الطلب للمراجعة'),
        ),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceSummary extends StatelessWidget {
  const _ServiceSummary({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          ServiceArtwork(service: service, size: 68, radius: 16),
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
                Text(service.title, style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  formatEGP(service.price),
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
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

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final Color background =
        selected ? scheme.primaryContainer : scheme.surfaceContainerLow;
    final Color titleColor =
        selected ? scheme.onPrimaryContainer : scheme.onSurface;
    final Color bodyColor = selected
        ? scheme.onPrimaryContainer.withValues(alpha: 0.86)
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: 'الدفع عبر ${method.label}',
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.75),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      paymentMethodIcon(method),
                      size: 24,
                      color:
                          selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                method.label,
                                style: textTheme.titleMedium?.copyWith(
                                  color: titleColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 24,
                              color: selected ? scheme.primary : scheme.outline,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          method.instructions,
                          style: textTheme.bodySmall?.copyWith(
                            color: bodyColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TransferDetails extends StatelessWidget {
  const _TransferDetails({required this.method, required this.amount});

  final PaymentMethod method;
  final double amount;

  Future<void> _copyAccountValue(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: method.accountValue));
    if (!context.mounted) {
      return;
    }
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('تم نسخ ${method.accountLabel}.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                paymentMethodIcon(method),
                size: 20,
                color: scheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'بيانات التحويل عبر ${method.label}',
                  style: textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            method.accountLabel,
            style: textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  method.accountValue,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => _copyAccountValue(context),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('نسخ'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.7)),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'المبلغ المطلوب',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const SizedBox(width: 12),
              Text(
                formatEGP(amount),
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _ReceiptPlaceholder extends StatelessWidget {
  const _ReceiptPlaceholder({required this.onAttach});

  final VoidCallback onAttach;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 30,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'أرفق صورة إشعار التحويل',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'استخدم رابط صورة الإشعار، أو اعتمد الإيصال المولّد تلقائياً من الرقم المرجعي.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onAttach,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('إرفاق صورة الإشعار'),
          ),
        ],
      ),
    );
  }
}

class ReceiptAttachScreen extends StatefulWidget {
  const ReceiptAttachScreen({
    super.key,
    required this.service,
    required this.method,
    this.initial,
  });

  final Service service;
  final PaymentMethod method;
  final ReceiptAttachment? initial;

  @override
  State<ReceiptAttachScreen> createState() => _ReceiptAttachScreenState();
}

class _ReceiptAttachScreenState extends State<ReceiptAttachScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _referenceController;
  late final TextEditingController _urlController;
  String? _previewUrl;

  @override
  void initState() {
    super.initState();
    _referenceController = TextEditingController(
      text: widget.initial?.reference ?? '',
    );
    _urlController = TextEditingController(
      text: widget.initial?.imageUrl ?? '',
    );
    _previewUrl = widget.initial?.hasRemoteImage == true
        ? widget.initial!.imageUrl
        : null;
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _previewFromUrl() {
    FocusScope.of(context).unfocus();
    final String url = _urlController.text.trim();
    if (url.isEmpty) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'أدخل رابط الصورة أولاً، أو اترك الحقل فارغاً لاعتماد الإيصال المولّد.',
            ),
          ),
        );
      return;
    }
    if (!isHttpsUrl(url)) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content:
                Text('الرابط غير صالح. استخدم رابطاً مباشراً يبدأ بـ https://'),
          ),
        );
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _previewUrl = url);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final bool valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      HapticFeedback.heavyImpact();
      return;
    }
    final String url = _urlController.text.trim();
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(
      ReceiptAttachment(
        reference: _referenceController.text.trim(),
        imageUrl: url.isEmpty ? null : url,
      ),
    );
  }

  ReceiptAttachment get _previewReceipt {
    final String reference = _referenceController.text.trim();
    return ReceiptAttachment(
      reference: reference.isEmpty ? '000000' : reference,
      imageUrl: _previewUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('صورة إشعار التحويل')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _ServiceSummary(service: widget.service),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 20,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'أرفق صورة إشعار التحويل برابط مباشر، أو اترك الرابط فارغاً لاعتماد إيصال التحويل المولّد تلقائياً من الرقم المرجعي.',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _referenceController,
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    final String reference = (value ?? '').trim();
                    if (reference.length < 4) {
                      return 'أدخل الرقم المرجعي المكوّن من 4 خانات على الأقل.';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'الرقم المرجعي للعملية',
                    hintText: 'FWR-938271',
                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  autocorrect: false,
                  enableSuggestions: false,
                  onFieldSubmitted: (_) => _previewFromUrl(),
                  onChanged: (value) {
                    if (value.trim().isEmpty && _previewUrl != null) {
                      setState(() => _previewUrl = null);
                    }
                  },
                  validator: (value) {
                    final String url = (value ?? '').trim();
                    if (url.isNotEmpty && !isHttpsUrl(url)) {
                      return 'أدخل رابطاً صحيحاً يبدأ بـ https://';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'رابط صورة الإشعار (اختياري)',
                    hintText: 'https://example.com/receipt.jpg',
                    prefixIcon: Icon(Icons.link_rounded),
                    helperText:
                        'الصق رابطاً مباشراً للصورة، أو اتركه فارغاً لاعتماد الإيصال المولّد.',
                    helperMaxLines: 2,
                    errorMaxLines: 2,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _previewFromUrl,
                    icon: const Icon(Icons.image_search_rounded, size: 20),
                    label: const Text('معاينة الصورة من الرابط'),
                  ),
                ),
                const SizedBox(height: 4),
                SectionHeader(
                  title: 'معاينة الإيصال',
                  subtitle: _previewUrl == null
                      ? 'سيُرفق الإيصال المولّد بالبيانات الظاهرة أدناه.'
                      : 'تأكد من وضوح الصورة قبل إرفاقها بالطلب.',
                ),
                const SizedBox(height: 12),
                ReceiptPreview(
                  receipt: _previewReceipt,
                  method: widget.method,
                  amount: widget.service.price,
                  serviceTitle: widget.service.title,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _BottomActionBar(
        child: FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.attach_file_rounded),
          label: const Text('تأكيد إرفاق الإيصال'),
        ),
      ),
    );
  }
}

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final AppStore store = StoreScope.of(context);
    final Order? order = store.orderById(orderId);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('تم إرسال الطلب'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: context.successContainerColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 52,
                    color: context.successColor,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'تم إرسال طلبك بنجاح',
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'طلبك الآن قيد مراجعة الإدارة. ستظهر نتيجة مراجعة إشعار التحويل في صفحة طلباتي.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              if (order != null)
                _SuccessSummary(order: order)
              else
                Text(
                  'تعذّر العثور على تفاصيل الطلب.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(true),
                  icon: const Icon(Icons.receipt_long_rounded),
                  label: const Text('عرض طلباتي'),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('متابعة التسوق'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessSummary extends StatelessWidget {
  const _SuccessSummary({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(status: order.status),
              const Spacer(),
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
          const SizedBox(height: 14),
          Row(
            children: [
              ServiceArtwork(service: order.service, size: 56, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.service.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      order.service.category,
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.7)),
          const SizedBox(height: 10),
          _KeyValueRow(
            label: 'المبلغ',
            value: formatEGP(order.amount),
            emphasize: true,
          ),
          _KeyValueRow(
            label: 'طريقة الدفع',
            value: order.paymentMethod.label,
          ),
          _KeyValueRow(
            label: 'الرقم المرجعي',
            value: order.receipt.reference,
            ltr: true,
          ),
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.ltr = false,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool ltr;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextStyle? style = emphasize
        ? theme.textTheme.titleSmall?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w800,
          )
        : theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w700,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
