import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/l10n/generated/app_localizations.dart';
import 'package:gitflowy/presentation/providers/repository_providers.dart';
import 'package:gitflowy/presentation/widgets/diff_view.dart';

/// Diff viewer panel embeddable in the main content area.
class DiffViewerPanel extends ConsumerWidget {
  const DiffViewerPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diffAsync = ref.watch(diffProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.difference_outlined, size: 18),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context).labelLocalChanges,
                  style: theme.textTheme.titleSmall),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh, size: 18),
                tooltip: AppLocalizations.of(context).tooltipRefresh,
                onPressed: () => ref.invalidate(diffProvider),
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                tooltip: AppLocalizations.of(context).tooltipBackToDashboard,
                onPressed: () => ref.read(activePanelProvider.notifier).state =
                    ContentPanel.dashboard,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ),
        Expanded(
          child: diffAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline,
                        size: 48, color: theme.colorScheme.error),
                    const SizedBox(height: 16),
                    Text(error.toString(), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => ref.invalidate(diffProvider),
                      icon: const Icon(Icons.refresh),
                      label: Text(AppLocalizations.of(context).buttonTryAgain),
                    ),
                  ],
                ),
              ),
            ),
            data: (diff) {
              if (diff.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 48, color: Colors.green.shade700),
                      const SizedBox(height: 16),
                      Text(AppLocalizations.of(context).messageNoLocalChanges,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context).messageWorkingTreeClean,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: diff.files.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            children: [
                              Text(
                                AppLocalizations.of(context).filesChangedCount(diff.files.length),
                                style:
                                    theme.textTheme.bodySmall?.copyWith(
                                  color:
                                      theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '+${diff.totalAdditions} −${diff.totalDeletions}',
                                style:
                                    theme.textTheme.bodySmall?.copyWith(
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: DiffView(fileDiff: diff.files[index - 1]),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
