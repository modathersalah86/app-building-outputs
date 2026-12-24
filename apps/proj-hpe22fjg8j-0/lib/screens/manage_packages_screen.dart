import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_controller.dart';
import '../widgets/common.dart';

class ManagePackagesScreen extends StatelessWidget {
  const ManagePackagesScreen({
    super.key,
    required this.controller,
    required this.gameId,
  });

  final StoreController controller;
  final String gameId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final game = controller.gameById(gameId);

        if (game == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('إدارة الباقات')),
            body: CalmEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'اللعبة غير متاحة',
              message: 'ربما تم حذف هذه اللعبة من لوحة التحكم.',
              action: FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('العودة'),
              ),
            ),
          );
        }

        final packages = game.packages;

        return Scaffold(
          appBar: AppBar(title: Text('باقات ${game.name}')),
          body: packages.isEmpty
              ? const CalmEmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'لا توجد باقات بعد',
                  message:
                      'أضف أول باقة لتظهر للعملاء داخل صفحة اللعبة. يمكنك تحديد السعر والبونص وحالة الظهور.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    Text(
                      'فعّل أو أوقف ظهور أي باقة، وعدّل الأسعار والبونص في أي وقت.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                    ),
                    const SizedBox(height: 12),
                    for (final pkg in packages)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PackageAdminCard(
                          controller: controller,
                          game: game,
                          package: pkg,
                        ),
                      ),
                  ],
                ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _openPackageDialog(
                  context,
                  controller: controller,
                  game: game,
                  package: null,
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة باقة'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PackageAdminCard extends StatelessWidget {
  const _PackageAdminCard({
    required this.controller,
    required this.game,
    required this.package,
  });

  final StoreController controller;
  final Game game;
  final GamePackage package;

  Future<void> _delete(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'حذف الباقة؟',
      message:
          'سيتم إزالة "${package.title}" من صفحة ${game.name}. لن تتأثر الطلبات السابقة.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    controller.deletePackage(game.id, package.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('تم حذف باقة ${package.title}')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  game.currencyIcon,
                  size: 24,
                  color: scheme.onPrimaryContainer,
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
                        color: scheme.onSurface,
                      ),
                    ),
                    if (package.bonus != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        package.bonus!,
                        style: text.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      formatSdg(package.price),
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message:
                    package.enabled ? 'إيقاف ظهور الباقة' : 'تفعيل ظهور الباقة',
                child: Switch(
                  value: package.enabled,
                  onChanged: (value) =>
                      controller.setPackageEnabled(game.id, package.id, value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InfoPill(
                icon: package.enabled
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                label: package.enabled ? 'ظاهرة في المتجر' : 'مخفية من المتجر',
              ),
              TextButton.icon(
                onPressed: () => _openPackageDialog(
                  context,
                  controller: controller,
                  game: game,
                  package: package,
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('تعديل'),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                onPressed: () => _delete(context),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('حذف'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> _openPackageDialog(
  BuildContext context, {
  required StoreController controller,
  required Game game,
  required GamePackage? package,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _PackageFormDialog(
      controller: controller,
      gameId: game.id,
      package: package,
    ),
  );
}

class _PackageFormDialog extends StatefulWidget {
  const _PackageFormDialog({
    required this.controller,
    required this.gameId,
    this.package,
  });

  final StoreController controller;
  final String gameId;
  final GamePackage? package;

  @override
  State<_PackageFormDialog> createState() => _PackageFormDialogState();
}

class _PackageFormDialogState extends State<_PackageFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _bonusController;
  late bool _enabled;

  @override
  void initState() {
    super.initState();
    final package = widget.package;
    _titleController = TextEditingController(text: package?.title ?? '');
    _priceController = TextEditingController(
      text: package == null ? '' : package.price.toString(),
    );
    _bonusController = TextEditingController(text: package?.bonus ?? '');
    _enabled = package?.enabled ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _bonusController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleController.text.trim();
    final price = int.parse(_priceController.text.trim());
    final bonusText = _bonusController.text.trim();
    final bonus = bonusText.isEmpty ? null : bonusText;

    if (widget.package == null) {
      widget.controller.addPackage(
        widget.gameId,
        title: title,
        price: price,
        bonus: bonus,
        enabled: _enabled,
      );
    } else {
      widget.controller.updatePackage(
        widget.gameId,
        widget.package!.id,
        title: title,
        price: price,
        bonus: bonus,
        enabled: _enabled,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.package != null;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      scrollable: true,
      title: Text(editing ? 'تعديل الباقة' : 'إضافة باقة جديدة'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'اسم الباقة',
                  hintText: 'مثال: 520 جوهرة',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'أدخل اسم الباقة'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'السعر (ج.س)',
                  hintText: 'مثال: 6500',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  final price = int.tryParse(value?.trim() ?? '');
                  if (price == null || price <= 0) {
                    return 'أدخل سعراً صحيحاً أكبر من صفر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bonusController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'البونص (اختياري)',
                  hintText: 'مثال: مكافأة +20',
                  prefixIcon: Icon(Icons.card_giftcard_outlined),
                ),
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _enabled,
                onChanged: (value) => setState(() => _enabled = value),
                title: Text(
                  'تظهر للعملاء',
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  'يمكن للعملاء طلب هذه الباقة من المتجر.',
                  style:
                      text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _save,
                child: Text(editing ? 'حفظ' : 'إضافة'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
