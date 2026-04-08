import 'package:flutter/material.dart';
import 'package:gitflowy/domain/entities/file_change.dart';

/// Displays a file change with an appropriate icon and status badge.
class FileChangeListTile extends StatelessWidget {
  const FileChangeListTile({
    super.key,
    required this.change,
    this.onTap,
  });

  final FileChange change;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, color) = _iconAndColor(theme);

    return ListTile(
      dense: true,
      onTap: onTap,
      leading: Icon(icon, color: color, size: 18),
      title: Text(
        change.fileName,
        style: theme.textTheme.bodyMedium,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: change.directory.isNotEmpty
          ? Text(
              change.directory,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          change.type.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  (IconData, Color) _iconAndColor(ThemeData theme) => switch (change.type) {
    FileChangeType.modified => (Icons.edit_outlined, Colors.orange.shade700),
    FileChangeType.added => (Icons.add_circle_outline, Colors.green.shade700),
    FileChangeType.deleted => (Icons.remove_circle_outline, Colors.red.shade700),
    FileChangeType.renamed => (Icons.drive_file_rename_outline, Colors.blue.shade700),
    FileChangeType.copied => (Icons.file_copy_outlined, Colors.blue.shade700),
    FileChangeType.untracked => (Icons.fiber_new_outlined, Colors.teal.shade700),
    FileChangeType.conflicted => (Icons.warning_amber_rounded, Colors.red.shade900),
  };
}
