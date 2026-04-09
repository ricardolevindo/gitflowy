import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/domain/entities/file_node.dart';
import 'package:gitflowy/l10n/generated/app_localizations.dart';
import 'package:gitflowy/presentation/providers/repository_providers.dart';

/// Sidebar file explorer with lazy-loading tree view.
///
/// Displays the repository's file structure like a lightweight IDE.
/// Folders expand on click and load children lazily.
class FileExplorer extends ConsumerWidget {
  const FileExplorer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fileTreeAsync = ref.watch(fileTreeProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Text(
            AppLocalizations.of(context).labelExplorer,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Expanded(
          child: fileTreeAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                error.toString(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
            data: (nodes) {
              if (nodes.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    AppLocalizations.of(context).messageEmptyDirectory,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: nodes.length,
                itemBuilder: (context, index) => _FileNodeWidget(
                  node: nodes[index],
                  depth: 0,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FileNodeWidget extends ConsumerStatefulWidget {
  const _FileNodeWidget({
    required this.node,
    required this.depth,
  });

  final FileNode node;
  final int depth;

  @override
  ConsumerState<_FileNodeWidget> createState() => _FileNodeWidgetState();
}

class _FileNodeWidgetState extends ConsumerState<_FileNodeWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFolder = widget.node.isFolder;
    final openFilePath = ref.watch(openFilePathProvider);
    final isSelected = !isFolder && widget.node.path == openFilePath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: isSelected
              ? theme.colorScheme.primaryContainer.withValues(alpha: 0.5)
              : Colors.transparent,
          child: InkWell(
            onTap: () {
              if (isFolder) {
                setState(() => _isExpanded = !_isExpanded);
              } else {
                ref.read(openFilePathProvider.notifier).state =
                    widget.node.path;
                ref.read(activePanelProvider.notifier).state =
                    ContentPanel.fileViewer;
              }
            },
            child: Padding(
              padding: EdgeInsets.only(
                left: 8.0 + widget.depth * 16.0,
                right: 8,
                top: 3,
                bottom: 3,
              ),
              child: Row(
                children: [
                  if (isFolder)
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_right,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    )
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: 4),
                  Icon(
                    _iconForNode(widget.node),
                    size: 16,
                    color: _iconColor(widget.node, theme),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.node.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight:
                            isFolder ? FontWeight.w500 : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isFolder && _isExpanded) _FolderChildren(node: widget.node, depth: widget.depth),
      ],
    );
  }

  IconData _iconForNode(FileNode node) {
    if (node.isFolder) {
      return _isExpanded ? Icons.folder_open : Icons.folder;
    }
    final ext = node.name.split('.').last.toLowerCase();
    return switch (ext) {
      'dart' => Icons.code,
      'yaml' || 'yml' => Icons.settings,
      'json' => Icons.data_object,
      'md' => Icons.description,
      'txt' => Icons.text_snippet,
      'png' || 'jpg' || 'jpeg' || 'gif' || 'svg' => Icons.image,
      'lock' => Icons.lock,
      _ => Icons.insert_drive_file,
    };
  }

  Color _iconColor(FileNode node, ThemeData theme) {
    if (node.isFolder) return theme.colorScheme.primary;
    final ext = node.name.split('.').last.toLowerCase();
    return switch (ext) {
      'dart' => Colors.blue,
      'yaml' || 'yml' => Colors.orange,
      'json' => Colors.amber.shade700,
      'md' => Colors.teal,
      _ => theme.colorScheme.onSurfaceVariant,
    };
  }
}

/// Lazily loads and displays children of a folder.
class _FolderChildren extends ConsumerWidget {
  const _FolderChildren({required this.node, required this.depth});

  final FileNode node;
  final int depth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(directoryChildrenProvider(node.path));

    return childrenAsync.when(
      loading: () => Padding(
        padding: EdgeInsets.only(left: 24.0 + depth * 16.0),
        child: const SizedBox(
          height: 24,
          child: Center(
            child: SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 1.5),
            ),
          ),
        ),
      ),
      error: (error, _) => Padding(
        padding: EdgeInsets.only(left: 24.0 + depth * 16.0),
        child: Text(
          AppLocalizations.of(context).messageErrorLoading,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
        ),
      ),
      data: (children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final child in children)
            _FileNodeWidget(node: child, depth: depth + 1),
        ],
      ),
    );
  }
}
