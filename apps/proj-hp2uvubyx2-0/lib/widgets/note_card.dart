import 'package:flutter/material.dart';

import '../models/note.dart';
import '../utils/format.dart';

enum NoteCardAction { edit, pin, unpin, trash, restore, deleteForever }

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.trashed,
    required this.onTap,
    required this.onAction,
  });

  final Note note;
  final bool trashed;
  final VoidCallback? onTap;
  final ValueChanged<NoteCardAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pinned = note.pinned && !trashed;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        note.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  if (!trashed)
                    IconButton(
                      onPressed: () => onAction(
                        note.pinned ? NoteCardAction.unpin : NoteCardAction.pin,
                      ),
                      tooltip: note.pinned ? 'Unpin note' : 'Pin note',
                      color: pinned ? colors.primary : colors.onSurfaceVariant,
                      icon: Icon(
                        note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                      ),
                    ),
                  PopupMenuButton<NoteCardAction>(
                    tooltip: 'Note options',
                    onSelected: onAction,
                    itemBuilder: (BuildContext context) {
                      if (trashed) {
                        return <PopupMenuEntry<NoteCardAction>>[
                          const PopupMenuItem<NoteCardAction>(
                            value: NoteCardAction.restore,
                            child: _MenuRow(
                              icon: Icons.restore,
                              label: 'Restore',
                            ),
                          ),
                          PopupMenuItem<NoteCardAction>(
                            value: NoteCardAction.deleteForever,
                            child: _MenuRow(
                              icon: Icons.delete_forever_outlined,
                              label: 'Delete forever',
                              color: colors.error,
                            ),
                          ),
                        ];
                      }
                      return <PopupMenuEntry<NoteCardAction>>[
                        const PopupMenuItem<NoteCardAction>(
                          value: NoteCardAction.edit,
                          child: _MenuRow(
                            icon: Icons.edit_outlined,
                            label: 'Edit',
                          ),
                        ),
                        PopupMenuItem<NoteCardAction>(
                          value: note.pinned
                              ? NoteCardAction.unpin
                              : NoteCardAction.pin,
                          child: _MenuRow(
                            icon: note.pinned
                                ? Icons.push_pin_outlined
                                : Icons.push_pin,
                            label: note.pinned ? 'Unpin note' : 'Pin note',
                          ),
                        ),
                        const PopupMenuItem<NoteCardAction>(
                          value: NoteCardAction.trash,
                          child: _MenuRow(
                            icon: Icons.delete_outline,
                            label: 'Move to trash',
                          ),
                        ),
                      ];
                    },
                  ),
                ],
              ),
              if (note.preview.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    note.preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.schedule,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      formatEdited(note.updatedAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (pinned)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        'Pinned',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color),
          ),
        ),
      ],
    );
  }
}
