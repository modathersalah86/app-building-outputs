import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../widgets/common.dart';

class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.existing});

  final Service? existing;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageUrlController;
  late String _category;
  late String _emoji;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final Service? existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _priceController = TextEditingController(
      text: existing == null ? '' : priceToInput(existing.price),
    );
    _imageUrlController = TextEditingController(text: existing?.imageUrl ?? '');
    _category = existing?.category ?? kServiceCategories.first;
    _emoji = existing?.emoji ?? kServiceEmojis.first;
    if (!kServiceCategories.contains(_category)) {
      _category = kServiceCategories.first;
    }
    if (!kServiceEmojis.contains(_emoji)) {
      _emoji = kServiceEmojis.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Service get _previewService {
    final String title = _titleController.text.trim();
    final String description = _descriptionController.text.trim();
    final double price = parsePriceInput(_priceController.text) ?? 0;
    return Service(
      id: widget.existing?.id ?? 'preview',
      title: title.isEmpty ? 'اسم الخدمة' : title,
      category: _category,
      description: description.isEmpty
          ? 'وصف قصير يوضح ما يحصل عليه العميل.'
          : description,
      price: price,
      emoji: _emoji,
      imageUrl: _imageUrlController.text.trim(),
      isActive: widget.existing?.isActive ?? true,
    );
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.heavyImpact();
      return;
    }
    final double price = parsePriceInput(_priceController.text)!;
    final AppStore store = StoreScope.of(context, listen: false);
    final String title = _titleController.text.trim();
    final String description = _descriptionController.text.trim();
    final String imageUrl = _imageUrlController.text.trim();

    if (_isEditing) {
      store.updateService(
        widget.existing!.copyWith(
          title: title,
          category: _category,
          description: description,
          price: price,
          emoji: _emoji,
          imageUrl: imageUrl,
        ),
      );
    } else {
      store.addService(
        title: title,
        category: _category,
        description: description,
        price: price,
        emoji: _emoji,
        imageUrl: imageUrl,
      );
    }

    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'تم حفظ تعديلات الخدمة.'
                : 'تمت إضافة الخدمة إلى المتجر.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل الخدمة' : 'إضافة خدمة جديدة'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                const SectionHeader(
                  title: 'معاينة الخدمة',
                  subtitle: 'هكذا ستظهر الخدمة للعملاء في واجهة المتجر.',
                ),
                const SizedBox(height: 12),
                AnimatedBuilder(
                  animation: Listenable.merge([
                    _titleController,
                    _descriptionController,
                    _priceController,
                    _imageUrlController,
                  ]),
                  builder: (context, _) =>
                      _ServicePreviewCard(service: _previewService),
                ),
                const SizedBox(height: 24),
                const SectionHeader(
                  title: 'بيانات الخدمة',
                  subtitle: 'أدخل الاسم والتصنيف والسعر والوصف.',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if ((value ?? '').trim().length < 3) {
                      return 'أدخل اسماً للخدمة (3 أحرف على الأقل).';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'اسم الخدمة',
                    hintText: 'مثال: شدات ببجي موبايل',
                    prefixIcon: Icon(Icons.sell_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'التصنيف',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final String category in kServiceCategories)
                      ChoiceChip(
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
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  validator: (value) {
                    final double? price = parsePriceInput(value ?? '');
                    if (price == null) {
                      return 'أدخل سعراً صحيحاً بالأرقام.';
                    }
                    if (price <= 0) {
                      return 'السعر يجب أن يكون أكبر من صفر.';
                    }
                    if (price > 1000000) {
                      return 'السعر كبير جداً.';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'السعر',
                    hintText: '120',
                    prefixIcon: Icon(Icons.payments_outlined),
                    suffixText: 'ج.م',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if ((value ?? '').trim().length < 8) {
                      return 'أضف وصفاً قصيراً (8 أحرف على الأقل).';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'وصف الخدمة',
                    hintText: 'اشرح ما يحصل عليه العميل ومدة التنفيذ المتوقعة.',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(
                  title: 'صورة الخدمة',
                  subtitle: 'اختر رمزاً معبّراً، أو أضف رابط صورة خارجياً.',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final String emoji in kServiceEmojis)
                      _EmojiChoice(
                        emoji: emoji,
                        selected: _emoji == emoji,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _emoji = emoji);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _imageUrlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  autocorrect: false,
                  enableSuggestions: false,
                  validator: (value) {
                    final String url = (value ?? '').trim();
                    if (url.isNotEmpty && !isHttpsUrl(url)) {
                      return 'أدخل رابطاً صحيحاً يبدأ بـ https://';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'رابط صورة الخدمة (اختياري)',
                    hintText: 'https://example.com/service.jpg',
                    prefixIcon: Icon(Icons.image_outlined),
                    helperText:
                        'اترك الحقل فارغاً لاستخدام الرمز المختار كصورة للخدمة.',
                    helperMaxLines: 2,
                    errorMaxLines: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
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
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.save_rounded : Icons.add_rounded,
                    ),
                    label: Text(
                      _isEditing ? 'حفظ التعديلات' : 'إضافة الخدمة',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServicePreviewCard extends StatelessWidget {
  const _ServicePreviewCard({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final bool hasPrice = service.price > 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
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
                const SizedBox(height: 8),
                Text(
                  hasPrice ? formatEGP(service.price) : 'السعر غير محدد',
                  style: textTheme.titleMedium?.copyWith(
                    color: hasPrice ? scheme.primary : scheme.onSurfaceVariant,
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

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final BorderRadius radius = BorderRadius.circular(16);
    return Semantics(
      button: true,
      selected: selected,
      label: 'رمز $emoji',
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 24, height: 1.1),
                ),
                if (selected)
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
