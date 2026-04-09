import 'package:flutter/material.dart';
import 'package:gitflowy/domain/entities/diff_result.dart';
import 'package:gitflowy/l10n/generated/app_localizations.dart';
import 'package:gitflowy/presentation/theme/app_theme.dart';

/// Renders a unified diff view for a single file.
class DiffView extends StatelessWidget {
  const DiffView({super.key, required this.fileDiff});

  final FileDiff fileDiff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (fileDiff.isBinary) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          AppLocalizations.of(context).messageBinaryFile,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontStyle: FontStyle.italic,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // File header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            border: Border(
              bottom: BorderSide(color: theme.dividerColor),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  fileDiff.path,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _StatBadge(
                label: '+${fileDiff.additions}',
                color: isDark
                    ? AppTheme.diffAdditionTextDark
                    : AppTheme.diffAdditionTextLight,
              ),
              const SizedBox(width: 8),
              _StatBadge(
                label: '-${fileDiff.deletions}',
                color: isDark
                    ? AppTheme.diffDeletionTextDark
                    : AppTheme.diffDeletionTextLight,
              ),
            ],
          ),
        ),
        // Diff content
        for (final hunk in fileDiff.hunks) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
            child: Text(
              hunk.header,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          ...hunk.lines.map((line) => _DiffLineWidget(line: line, isDark: isDark)),
        ],
      ],
    );
  }
}

class _DiffLineWidget extends StatelessWidget {
  const _DiffLineWidget({required this.line, required this.isDark});

  final DiffLine line;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor, prefix) = switch (line.type) {
      DiffLineType.addition => (
          isDark ? AppTheme.diffAdditionDark : AppTheme.diffAdditionLight,
          isDark ? AppTheme.diffAdditionTextDark : AppTheme.diffAdditionTextLight,
          '+',
        ),
      DiffLineType.deletion => (
          isDark ? AppTheme.diffDeletionDark : AppTheme.diffDeletionLight,
          isDark ? AppTheme.diffDeletionTextDark : AppTheme.diffDeletionTextLight,
          '-',
        ),
      DiffLineType.context => (
          Colors.transparent,
          Theme.of(context).colorScheme.onSurface,
          ' ',
        ),
    };

    return Container(
      width: double.infinity,
      color: bgColor,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text(
              '${line.oldLineNumber ?? ""}',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 40,
            child: Text(
              '${line.newLineNumber ?? ""}',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$prefix${line.content}',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: 'monospace',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}
