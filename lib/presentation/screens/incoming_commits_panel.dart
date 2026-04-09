import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/l10n/generated/app_localizations.dart';
import 'package:gitflowy/presentation/providers/repository_providers.dart';
import 'package:gitflowy/presentation/widgets/commit_list_tile.dart';

/// Incoming commits panel embeddable in the main content area.
class IncomingCommitsPanel extends ConsumerWidget {
  const IncomingCommitsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commitsAsync = ref.watch(incomingCommitsProvider);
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
              const Icon(Icons.list_alt, size: 18),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context).labelIncomingUpdates,
                  style: theme.textTheme.titleSmall),
              const Spacer(),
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
          child: commitsAsync.when(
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
                      onPressed: () =>
                          ref.invalidate(incomingCommitsProvider),
                      icon: const Icon(Icons.refresh),
                      label: Text(AppLocalizations.of(context).buttonTryAgain),
                    ),
                  ],
                ),
              ),
            ),
            data: (commits) {
              if (commits.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 48, color: Colors.green.shade700),
                      const SizedBox(height: 16),
                      Text(AppLocalizations.of(context).messageNoIncomingUpdates,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context).messageBranchUpToDate,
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
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: commits.length + 1,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            AppLocalizations.of(context).updatesAvailableCount(commits.length),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color:
                                  theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      }
                      return CommitListTile(
                          commit: commits[index - 1]);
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
