import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/l10n/generated/app_localizations.dart';
import 'package:gitflowy/presentation/providers/repository_providers.dart';

/// Top menu bar with File, Repository, View, Help menus.
///
/// Uses Flutter's native [MenuBar] for a desktop-appropriate feel.
class AppMenuBar extends ConsumerWidget {
  const AppMenuBar({super.key, required this.child});

  /// Supported languages sorted alphabetically by display name.
  static const _supportedLanguages = [
    (locale: Locale('de'), label: 'Deutsch'),
    (locale: Locale('en'), label: 'English'),
    (locale: Locale('es'), label: 'Español'),
    (locale: Locale('fr'), label: 'Français'),
    (locale: Locale('it'), label: 'Italiano'),
    (locale: Locale('pt'), label: 'Português (Brasil)'),
  ];

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        MenuBar(
          children: [
            _fileMenu(context, ref, l10n),
            _repositoryMenu(context, ref, l10n),
            _viewMenu(ref, l10n),
            _helpMenu(context, l10n),
          ],
        ),
        Expanded(child: child),
      ],
    );
  }

  SubmenuButton _fileMenu(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    return SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _addRepository(context, ref, l10n),
          shortcut: const SingleActivator(LogicalKeyboardKey.keyO,
              control: true),
          leadingIcon: const Icon(Icons.add, size: 18),
          child: Text(l10n.menuAddRepository),
        ),
        MenuItemButton(
          onPressed: () => _removeSelectedRepository(context, ref, l10n),
          leadingIcon: const Icon(Icons.remove_circle_outline, size: 18),
          child: Text(l10n.menuRemoveRepository),
        ),
        const Divider(),
        MenuItemButton(
          onPressed: () => SystemNavigator.pop(),
          shortcut: const SingleActivator(LogicalKeyboardKey.keyQ,
              control: true),
          leadingIcon: const Icon(Icons.exit_to_app, size: 18),
          child: Text(l10n.menuExit),
        ),
      ],
      child: Text(l10n.menuFile),
    );
  }

  SubmenuButton _repositoryMenu(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final hasRepo =
        ref.watch(selectedRepositoryPathProvider) != null;

    return SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: hasRepo ? () => _fetchRepository(context, ref, l10n) : null,
          shortcut: const SingleActivator(LogicalKeyboardKey.keyF,
              control: true, shift: true),
          leadingIcon: const Icon(Icons.cloud_download_outlined, size: 18),
          child: Text(l10n.menuFetch),
        ),
        MenuItemButton(
          onPressed: hasRepo ? () => _pullRepository(context, ref) : null,
          shortcut: const SingleActivator(LogicalKeyboardKey.keyP,
              control: true, shift: true),
          leadingIcon: const Icon(Icons.sync, size: 18),
          child: Text(l10n.menuPullSafePull),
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
          child: Text(l10n.menuRefresh),
        ),
      ],
      child: Text(l10n.menuRepository),
    );
  }

  SubmenuButton _viewMenu(WidgetRef ref, AppLocalizations l10n) {
    final currentLocale = ref.watch(localeProvider);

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
          child: Text(l10n.menuToggleExplorer),
        ),
        MenuItemButton(
          onPressed: () {
            final current = ref.read(changesVisibleProvider);
            ref.read(changesVisibleProvider.notifier).state = !current;
          },
          shortcut: const SingleActivator(LogicalKeyboardKey.keyG,
              control: true, shift: true),
          leadingIcon: const Icon(Icons.difference_outlined, size: 18),
          child: Text(l10n.menuToggleChanges),
        ),
        const Divider(),
        SubmenuButton(
          leadingIcon: const Icon(Icons.language, size: 18),
          menuChildren: [
            MenuItemButton(
              onPressed: () =>
                  ref.read(localeProvider.notifier).state = null,
              leadingIcon: currentLocale == null
                  ? const Icon(Icons.check, size: 16)
                  : const SizedBox(width: 16),
              child: Text(l10n.menuLanguageSystem),
            ),
            for (final lang in _supportedLanguages)
              MenuItemButton(
                onPressed: () =>
                    ref.read(localeProvider.notifier).state = lang.locale,
                leadingIcon: currentLocale?.languageCode == lang.locale.languageCode
                    ? const Icon(Icons.check, size: 16)
                    : const SizedBox(width: 16),
                child: Text(lang.label),
              ),
          ],
          child: Text(l10n.menuLanguage),
        ),
      ],
      child: Text(l10n.menuView),
    );
  }

  SubmenuButton _helpMenu(BuildContext context, AppLocalizations l10n) {
    return SubmenuButton(
      menuChildren: [
        MenuItemButton(
          onPressed: () => _showAbout(context, l10n),
          leadingIcon: const Icon(Icons.info_outline, size: 18),
          child: Text(l10n.menuAbout),
        ),
      ],
      child: Text(l10n.menuHelp),
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _addRepository(BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final result = await FilePicker.platform.getDirectoryPath(
      dialogTitle: l10n.dialogSelectGitFolder,
    );
    if (result == null) return;

    ref.read(workspaceProvider.notifier).addRepository(result);
  }

  void _removeSelectedRepository(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final workspace = ref.read(workspaceProvider);
    final selected = workspace.selectedRepository;
    if (selected == null) return;

    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.dialogRemoveRepositoryTitle),
        content: Text(
          l10n.dialogRemoveRepositoryContent(selected.name as String),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.buttonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.buttonRemove),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        ref.read(workspaceProvider.notifier).removeRepository(selected.path);
      }
    });
  }

  Future<void> _fetchRepository(BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final fetch = ref.read(fetchActionProvider);
    final result = await fetch();
    if (result == null || !context.mounted) return;
    result.when(
      success: (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.messageSuccessfullyCheckedForUpdates),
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

  void _showAbout(BuildContext context, AppLocalizations l10n) {
    showAboutDialog(
      context: context,
      applicationName: l10n.appTitle,
      applicationVersion: l10n.appVersion,
      applicationIcon: Icon(
        Icons.account_tree_rounded,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
      children: [
        Text(l10n.appDescription),
      ],
    );
  }
}
