import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/l10n/generated/app_localizations.dart';
import 'package:gitflowy/presentation/providers/repository_providers.dart';
import 'package:gitflowy/presentation/widgets/app_menu_bar.dart';
import 'package:gitflowy/presentation/widgets/file_explorer.dart';
import 'package:gitflowy/presentation/widgets/repository_switcher.dart';

/// The main application shell layout.
///
/// Structure:
///   ┌──────────────────────────────────────────┐
///   │              Menu Bar                     │
///   ├────────────┬─────────────────────────────┤
///   │  Sidebar   │       Main Content          │
///   │  - Repos   │  (Dashboard / Viewer / etc) │
///   │  - Explorer│                             │
///   │            │                             │
///   └────────────┴─────────────────────────────┘
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.contentBuilder});

  /// Builds the main content area based on active panel state.
  final Widget Function(BuildContext context, WidgetRef ref) contentBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showExplorer = ref.watch(explorerVisibleProvider);
    final theme = Theme.of(context);
    final workspace = ref.watch(workspaceProvider);

    return AppMenuBar(
      child: Scaffold(
        body: Row(
          children: [
            // Sidebar
            if (showExplorer)
              Container(
                width: 260,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  color: theme.colorScheme.surfaceContainerLow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Repository Switcher
                    const RepositorySwitcher(),
                    Divider(
                      height: 1,
                      color: theme.colorScheme.outlineVariant,
                    ),
                    // File Explorer
                    if (workspace.hasSelection)
                      const Expanded(child: FileExplorer())
                    else
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              AppLocalizations.of(context).messageAddRepositoryToStart,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            // Main Content
            Expanded(child: contentBuilder(context, ref)),
          ],
        ),
        // Status bar
        bottomNavigationBar: _StatusBar(workspace: workspace),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.workspace});

  final dynamic workspace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = workspace.selectedRepository;

    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
      ),
      child: Row(
        children: [
          if (selected != null) ...[
            Icon(Icons.folder_outlined,
                size: 14, color: theme.colorScheme.onPrimary),
            const SizedBox(width: 4),
            Text(
              selected.name as String,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimary,
              ),
            ),
            const SizedBox(width: 12),
            if (selected.currentBranch != null) ...[
              Icon(Icons.account_tree_outlined,
                  size: 14, color: theme.colorScheme.onPrimary),
              const SizedBox(width: 4),
              Text(
                selected.currentBranch!.value as String,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ],
          ] else
            Text(
              AppLocalizations.of(context).messageNoRepositorySelected,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimary,
              ),
            ),
          const Spacer(),
          Text(
            AppLocalizations.of(context).appTitle,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
