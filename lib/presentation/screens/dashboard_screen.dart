import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/application/pull_repository_safely.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/l10n/generated/app_localizations.dart';
import 'package:gitflowy/presentation/providers/repository_providers.dart';
import 'package:gitflowy/presentation/widgets/action_button.dart';
import 'package:gitflowy/presentation/widgets/file_change_list_tile.dart';
import 'package:gitflowy/presentation/widgets/status_card.dart';

/// The dashboard panel shown in the main content area.
///
/// No longer has its own Scaffold — it's embedded inside [MainShell].
class DashboardPanel extends ConsumerStatefulWidget {
  const DashboardPanel({super.key});

  @override
  ConsumerState<DashboardPanel> createState() => _DashboardPanelState();
}

class _DashboardPanelState extends ConsumerState<DashboardPanel> {
  bool _isFetching = false;
  bool _isPulling = false;

  @override
  Widget build(BuildContext context) {
    final statusAsync = ref.watch(statusProvider);
    final hasRepo = ref.watch(selectedRepositoryPathProvider) != null;

    if (!hasRepo) {
      return _NoRepoView();
    }

    return statusAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ErrorView(
        message: error.toString(),
        onRetry: () => ref.invalidate(statusProvider),
      ),
      data: (status) {
        if (status == null) return _NoRepoView();
        return _DashboardContent(
          status: status,
          isFetching: _isFetching,
          isPulling: _isPulling,
          onFetch: _handleFetch,
          onPull: _handlePull,
          onViewChanges: () {
            ref.read(activePanelProvider.notifier).state =
                ContentPanel.diffViewer;
          },
          onViewIncoming: () {
            ref.read(activePanelProvider.notifier).state =
                ContentPanel.incomingCommits;
          },
        );
      },
    );
  }

  Future<void> _handleFetch() async {
    setState(() => _isFetching = true);
    try {
      final fetch = ref.read(fetchActionProvider);
      final result = await fetch();
      if (!mounted || result == null) return;
      result.when(
        success: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).messageSuccessfullyCheckedForUpdates),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        failure: (f) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(f.userMessage),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        },
      );
    } finally {
      if (mounted) setState(() => _isFetching = false);
    }
  }

  Future<void> _handlePull() async {
    setState(() => _isPulling = true);
    try {
      final pull = ref.read(pullActionProvider);
      final result = await pull();
      if (!mounted || result == null) return;
      result.when(
        success: (outcome) {
          _showPullOutcome(outcome);
        },
        failure: (f) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(f.userMessage),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        },
      );
    } finally {
      if (mounted) setState(() => _isPulling = false);
    }
  }

  void _showPullOutcome(PullOutcome outcome) {
    final color = outcome.wasBlocked
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(outcome.message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
      ),
    );
  }
}

class _NoRepoView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.folder_open_outlined,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).messageNoRepositorySelected,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).messageAddRepositoryHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.status,
    required this.isFetching,
    required this.isPulling,
    required this.onFetch,
    required this.onPull,
    required this.onViewChanges,
    required this.onViewIncoming,
  });

  final GitStatus status;
  final bool isFetching;
  final bool isPulling;
  final VoidCallback onFetch;
  final VoidCallback onPull;
  final VoidCallback onViewChanges;
  final VoidCallback onViewIncoming;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BranchAndSyncCard(status: status),
              const SizedBox(height: 16),
              _ActionsRow(
                status: status,
                isFetching: isFetching,
                isPulling: isPulling,
                onFetch: onFetch,
                onPull: onPull,
                onViewChanges: onViewChanges,
                onViewIncoming: onViewIncoming,
              ),
              const SizedBox(height: 16),
              if (!status.isClean) _WorkingTreeCard(status: status),
            ],
          ),
        ),
      ),
    );
  }
}

class _BranchAndSyncCard extends StatelessWidget {
  const _BranchAndSyncCard({required this.status});

  final GitStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StatusCard(
      title: AppLocalizations.of(context).labelRepository,
      icon: Icons.folder_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_tree_outlined,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context).labelBranch(status.currentBranch.value),
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _SyncStatusBadge(status: status),
          const SizedBox(height: 4),
          Text(
            status.workingTreeSummary,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncStatusBadge extends StatelessWidget {
  const _SyncStatusBadge({required this.status});

  final GitStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final (icon, color, text) = _computeDisplay(context);

    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }

  (IconData, Color, String) _computeDisplay(BuildContext context) {
    if (status.hasConflicts) {
      return (
        Icons.error_outline,
        Colors.red.shade700,
        AppLocalizations.of(context).messageConflictsDetected,
      );
    }
    if (status.isDiverged) {
      return (
        Icons.warning_amber_rounded,
        Colors.orange.shade700,
        status.syncSummary,
      );
    }
    if (status.isBehind) {
      return (
        Icons.cloud_download_outlined,
        Colors.blue.shade700,
        status.syncSummary,
      );
    }
    if (status.isAhead) {
      return (
        Icons.cloud_upload_outlined,
        Colors.orange.shade700,
        status.syncSummary,
      );
    }
    return (
      Icons.check_circle_outline,
      Colors.green.shade700,
      status.syncSummary,
    );
  }
}

class _ActionsRow extends StatelessWidget {
  const _ActionsRow({
    required this.status,
    required this.isFetching,
    required this.isPulling,
    required this.onFetch,
    required this.onPull,
    required this.onViewChanges,
    required this.onViewIncoming,
  });

  final GitStatus status;
  final bool isFetching;
  final bool isPulling;
  final VoidCallback onFetch;
  final VoidCallback onPull;
  final VoidCallback onViewChanges;
  final VoidCallback onViewIncoming;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        ActionButton(
          label: AppLocalizations.of(context).buttonCheckForUpdates,
          icon: Icons.cloud_download_outlined,
          onPressed: onFetch,
          isLoading: isFetching,
        ),
        ActionButton(
          label: AppLocalizations.of(context).buttonSyncChanges,
          icon: Icons.sync,
          onPressed: onPull,
          isLoading: isPulling,
        ),
        OutlinedButton.icon(
          onPressed: onViewChanges,
          icon: const Icon(Icons.difference_outlined),
          label: Text(AppLocalizations.of(context).buttonViewChanges),
        ),
        OutlinedButton.icon(
          onPressed: status.isBehind ? onViewIncoming : null,
          icon: const Icon(Icons.list_alt),
          label: Text(
            status.isBehind
                ? AppLocalizations.of(context).labelIncomingUpdatesCount(status.behindCount)
                : AppLocalizations.of(context).labelNoIncomingUpdates,
          ),
        ),
      ],
    );
  }
}

class _WorkingTreeCard extends StatelessWidget {
  const _WorkingTreeCard({required this.status});

  final GitStatus status;

  @override
  Widget build(BuildContext context) {
    final allChanges = [
      ...status.conflictedFiles,
      ...status.stagedChanges.where((c) => !c.isConflicted),
      ...status.unstagedChanges.where((c) => !c.isConflicted),
      ...status.untrackedFiles,
    ];

    return StatusCard(
      title: AppLocalizations.of(context).labelChangedFiles,
      icon: Icons.insert_drive_file_outlined,
      trailing: Text(
        AppLocalizations.of(context).fileCount(allChanges.length),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      child: Column(
        children: [
          for (final change in allChanges)
            FileChangeListTile(change: change),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).messageSomethingWentWrong,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).buttonTryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
