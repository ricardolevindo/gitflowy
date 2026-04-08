import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/presentation/providers/repository_providers.dart';

/// Top menu bar with File, Repository, View, Help menus.
///
/// Uses Flutter's native [MenuBar] for a desktop-appropriate feel.
class AppMenuBar extends ConsumerWidget {
  const AppMenuBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        MenuBar(
          children: [
            _fileMenu(context, ref),
            _repositoryMenu(context, ref),
            _viewMenu(ref),
            _helpMenu(context),
          ],
        ),
        Expanded(child: child),
      ],
    );
  }

  SubmenuButton _fileMenu(BuildContext context, WidgetRef ref) {
    return SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _addRepository(context, ref),
          shortcut: const SingleActivator(LogicalKeyboardKey.keyO,
              control: true),
          leadingIcon: const Icon(Icons.add, size: 18),
          child: const Text('Add Repository'),
        ),
        MenuItemButton(
          onPressed: () => _removeSelectedRepository(context, ref),
          leadingIcon: const Icon(Icons.remove_circle_outline, size: 18),
          child: const Text('Remove Repository'),
        ),
        const Divider(),
        MenuItemButton(
          onPressed: () => SystemNavigator.pop(),
          shortcut: const SingleActivator(LogicalKeyboardKey.keyQ,
              control: true),
          leadingIcon: const Icon(Icons.exit_to_app, size: 18),
          child: const Text('Exit'),
        ),
      ],
      child: const Text('File'),
    );
  }

  SubmenuButton _repositoryMenu(BuildContext context, WidgetRef ref) {
    final hasRepo =
        ref.watch(selectedRepositoryPathProvider) != null;

    return SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: hasRepo ? () => _fetchRepository(context, ref) : null,
          shortcut: const SingleActivator(LogicalKeyboardKey.keyF,
              control: true, shift: true),
          leadingIcon: const Icon(Icons.cloud_download_outlined, size: 18),
          child: const Text('Fetch'),
        ),
        MenuItemButton(
          onPressed: hasRepo ? () => _pullRepository(context, ref) : null,
          shortcut: const SingleActivator(LogicalKeyboardKey.keyP,
              control: true, shift: true),
          leadingIcon: const Icon(Icons.sync, size: 18),
          child: const Text('Pull (Safe Pull)'),
        ),
        const Divider(),
        MenuItemButton(
          onPressed: hasRepo
              ? () {
                  ref.invalidate(statusProvider);
                  ref.invalidate(incomingCommitsProvider);
                  ref.invalidate(diffProvider);
                  ref.invalidate(fileTreeProvider);
                }
              : null,
          shortcut:
              const SingleActivator(LogicalKeyboardKey.f5),
          leadingIcon: const Icon(Icons.refresh, size: 18),
          child: const Text('Refresh'),
        ),
      ],
      child: const Text('Repository'),
    );
  }

  SubmenuButton _viewMenu(WidgetRef ref) {
    return SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: () {
            final current = ref.read(explorerVisibleProvider);
            ref.read(explorerVisibleProvider.notifier).state = !current;
          },
          shortcut: const SingleActivator(LogicalKeyboardKey.keyB,
              control: true),
          leadingIcon: const Icon(Icons.folder_open_outlined, size: 18),
          child: const Text('Toggle Explorer'),
        ),
        MenuItemButton(
          onPressed: () {
            final current = ref.read(changesVisibleProvider);
            ref.read(changesVisibleProvider.notifier).state = !current;
          },
          shortcut: const SingleActivator(LogicalKeyboardKey.keyG,
              control: true, shift: true),
          leadingIcon: const Icon(Icons.difference_outlined, size: 18),
          child: const Text('Toggle Changes'),
        ),
      ],
      child: const Text('View'),
    );
  }

  SubmenuButton _helpMenu(BuildContext context) {
    return SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _showAbout(context),
          leadingIcon: const Icon(Icons.info_outline, size: 18),
          child: const Text('About'),
        ),
      ],
      child: const Text('Help'),
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _addRepository(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Select a Git repository folder',
    );
    if (result == null) return;

    ref.read(workspaceProvider.notifier).addRepository(result);
  }

  void _removeSelectedRepository(BuildContext context, WidgetRef ref) {
    final workspace = ref.read(workspaceProvider);
    final selected = workspace.selectedRepository;
    if (selected == null) return;

    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Repository'),
        content: Text(
          'Remove "${selected.name}" from your workspace?\n'
          'This will not delete any files on disk.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        ref.read(workspaceProvider.notifier).removeRepository(selected.path);
      }
    });
  }

  Future<void> _fetchRepository(BuildContext context, WidgetRef ref) async {
    final fetch = ref.read(fetchActionProvider);
    final result = await fetch();
    if (result == null || !context.mounted) return;
    result.when(
      success: (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully checked for updates.'),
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
  }

  Future<void> _pullRepository(BuildContext context, WidgetRef ref) async {
    final pull = ref.read(pullActionProvider);
    final result = await pull();
    if (result == null || !context.mounted) return;
    result.when(
      success: (outcome) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(outcome.message),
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
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'GitFlowy',
      applicationVersion: '1.1.0',
      applicationIcon: Icon(
        Icons.account_tree_rounded,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
      children: [
        const Text(
          'A simple and safe Git desktop client for developers '
          'who want clarity without complexity.',
        ),
      ],
    );
  }
}
