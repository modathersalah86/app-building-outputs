import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/habit_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final HabitStore store;

  void _restoreSamples(BuildContext context) {
    HapticFeedback.lightImpact();
    store.resetToSample();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Sample habits restored')),
      );
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: const Text('Delete all habits?'),
          content: const Text(
            'This removes every habit and its history. You can bring back the samples later.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete all'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    HapticFeedback.mediumImpact();
    store.clearAll();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('All habits deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: store.resetToSample,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          _SettingsCard(
            children: <Widget>[
              _SettingsRow(
                leading: _IconBadge(
                  icon: Icons.brightness_6_outlined,
                  color: scheme.primary,
                ),
                title: 'Appearance',
                subtitle: 'Follows your device light or dark setting',
                trailing: Icon(
                  Icons.contrast_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Divider(indent: 76, endIndent: 16),
              _SettingsRow(
                leading: _IconBadge(
                  icon: Icons.restart_alt_rounded,
                  color: scheme.tertiary,
                ),
                title: 'Sample habits',
                subtitle: 'Bring back the three starter habits',
                action: TextButton(
                  onPressed: () => _restoreSamples(context),
                  child: const Text('Restore'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsCard(
            children: <Widget>[
              _SettingsRow(
                leading: _IconBadge(
                  icon: Icons.delete_outline_rounded,
                  color: scheme.error,
                ),
                title: 'Delete all habits',
                subtitle: 'Removes every habit and its history',
                action: TextButton(
                  style: TextButton.styleFrom(foregroundColor: scheme.error),
                  onPressed: () => _confirmDeleteAll(context),
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsCard(
            children: <Widget>[
              _SettingsRow(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  alignment: Alignment.center,
                  child: const Text('✅', style: TextStyle(fontSize: 22)),
                ),
                title: 'Load Test 5',
                subtitle: 'Version 1.0.0',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  'A calm daily checklist for building habits that stick. '
                  'Add a habit, check it off, and let the small wins add up.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Small steps, every day.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.leading,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.action,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              leading,
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          if (action != null)
            Padding(
              padding: const EdgeInsets.only(left: 60, top: 6),
              child: action,
            ),
        ],
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(13),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color),
    );
  }
}
