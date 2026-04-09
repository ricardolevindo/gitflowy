import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/application/add_repository.dart';
import 'package:gitflowy/application/fetch_repository.dart';
import 'package:gitflowy/application/get_diff.dart';
import 'package:gitflowy/application/get_file_tree.dart';
import 'package:gitflowy/application/get_incoming_commits.dart';
import 'package:gitflowy/application/get_repository_status.dart';
import 'package:gitflowy/application/open_file.dart';
import 'package:gitflowy/application/pull_repository_safely.dart';
import 'package:gitflowy/application/remove_repository.dart';
import 'package:gitflowy/domain/entities/commit.dart';
import 'package:gitflowy/domain/entities/diff_result.dart';
import 'package:gitflowy/domain/entities/file_node.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/entities/workspace.dart';
import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/domain/services/git_safety_service.dart';
import 'package:gitflowy/infrastructure/file_system_service.dart';
import 'package:gitflowy/infrastructure/git_cli_repository.dart';
import 'package:gitflowy/infrastructure/local_workspace_repository.dart';

// ---------------------------------------------------------------------------
// Workspace providers
// ---------------------------------------------------------------------------

/// The workspace holding all repositories.
final workspaceProvider =
    StateNotifierProvider<WorkspaceNotifier, Workspace>((ref) {
  return WorkspaceNotifier(ref);
});

class WorkspaceNotifier extends StateNotifier<Workspace> {
  WorkspaceNotifier(this._ref) : super(const Workspace()) {
    _load();
  }

  final Ref _ref;
  final _storage = LocalWorkspaceRepository();

  Future<void> _load() async {
    final result = await _storage.load();
    result.when(
      success: (ws) => state = ws,
      failure: (_) {},
    );
  }

  Future<void> _persist() async {
    await _storage.save(state);
  }

  void addRepository(String path) {
    const useCase = AddRepository();
    final result = useCase(state, path);
    result.when(
      success: (ws) {
        state = ws;
        _persist();
        // Invalidate status since selected repo may have changed
        _ref.invalidate(statusProvider);
        _ref.invalidate(incomingCommitsProvider);
        _ref.invalidate(diffProvider);
        _ref.invalidate(fileTreeProvider);
      },
      failure: (_) {},
    );
  }

  void removeRepository(String path) {
    const useCase = RemoveRepository();
    state = useCase(state, path);
    _persist();
    _ref.invalidate(statusProvider);
    _ref.invalidate(incomingCommitsProvider);
    _ref.invalidate(diffProvider);
    _ref.invalidate(fileTreeProvider);
  }

  void selectRepository(int index) {
    state = state.selectRepository(index);
    _persist();
    _ref.invalidate(statusProvider);
    _ref.invalidate(incomingCommitsProvider);
    _ref.invalidate(diffProvider);
    _ref.invalidate(fileTreeProvider);
  }
}

/// The path of the currently selected repository.
final selectedRepositoryPathProvider = Provider<String?>((ref) {
  final workspace = ref.watch(workspaceProvider);
  return workspace.selectedRepository?.path;
});

// ---------------------------------------------------------------------------
// Core providers (scoped to selected repository)
// ---------------------------------------------------------------------------

/// The [GitRepository] abstraction for the selected repository.
final gitRepositoryProvider = Provider<GitRepository?>((ref) {
  final path = ref.watch(selectedRepositoryPathProvider);
  if (path == null) return null;
  return GitCliRepository(workingDirectory: path);
});

/// Domain safety service — pure logic, no dependencies.
final gitSafetyServiceProvider = Provider((_) => const GitSafetyService());

/// File system service for the explorer.
final fileSystemServiceProvider = Provider((_) => const FileSystemService());

// ---------------------------------------------------------------------------
// Use-case providers
// ---------------------------------------------------------------------------

final getRepositoryStatusProvider = Provider<GetRepositoryStatus?>((ref) {
  final repo = ref.watch(gitRepositoryProvider);
  if (repo == null) return null;
  return GetRepositoryStatus(repository: repo);
});

final fetchRepositoryProvider = Provider<FetchRepository?>((ref) {
  final repo = ref.watch(gitRepositoryProvider);
  if (repo == null) return null;
  return FetchRepository(repository: repo);
});

final pullRepositorySafelyProvider = Provider<PullRepositorySafely?>((ref) {
  final repo = ref.watch(gitRepositoryProvider);
  if (repo == null) return null;
  return PullRepositorySafely(
    repository: repo,
    safetyService: ref.watch(gitSafetyServiceProvider),
  );
});

final getIncomingCommitsProvider = Provider<GetIncomingCommits?>((ref) {
  final repo = ref.watch(gitRepositoryProvider);
  if (repo == null) return null;
  return GetIncomingCommits(repository: repo);
});

final getDiffProvider = Provider<GetDiff?>((ref) {
  final repo = ref.watch(gitRepositoryProvider);
  if (repo == null) return null;
  return GetDiff(repository: repo);
});

final getFileTreeProvider = Provider<GetFileTree>((ref) {
  final fs = ref.watch(fileSystemServiceProvider);
  return GetFileTree(fileSystem: fs);
});

final openFileProvider = Provider<OpenFile>((ref) {
  final fs = ref.watch(fileSystemServiceProvider);
  return OpenFile(fileSystem: fs);
});

// ---------------------------------------------------------------------------
// Async data providers
// ---------------------------------------------------------------------------

/// Repository status — auto-refreshes when invalidated.
final statusProvider = FutureProvider<GitStatus?>((ref) async {
  final useCase = ref.watch(getRepositoryStatusProvider);
  if (useCase == null) return null;
  final result = await useCase();
  return result.when(
    success: (status) => status,
    failure: (f) => throw Exception(f.userMessage),
  );
});

/// Incoming commits from the remote.
final incomingCommitsProvider = FutureProvider<List<Commit>>((ref) async {
  final useCase = ref.watch(getIncomingCommitsProvider);
  if (useCase == null) return [];
  final result = await useCase();
  return result.when(
    success: (commits) => commits,
    failure: (f) => throw Exception(f.userMessage),
  );
});

/// Local diff (working tree changes).
final diffProvider = FutureProvider<DiffResult>((ref) async {
  final useCase = ref.watch(getDiffProvider);
  if (useCase == null) return const DiffResult(files: []);
  final result = await useCase();
  return result.when(
    success: (diff) => diff,
    failure: (f) => throw Exception(f.userMessage),
  );
});

/// File tree for the selected repository (top-level).
final fileTreeProvider = FutureProvider<List<FileNode>>((ref) async {
  final path = ref.watch(selectedRepositoryPathProvider);
  if (path == null) return [];
  final useCase = ref.watch(getFileTreeProvider);
  final result = await useCase(path);
  return result.when(
    success: (nodes) => nodes,
    failure: (f) => throw Exception(f.userMessage),
  );
});

/// Lazy-loads children of a specific directory.
final directoryChildrenProvider =
    FutureProvider.family<List<FileNode>, String>((ref, dirPath) async {
  final useCase = ref.watch(getFileTreeProvider);
  final result = await useCase(dirPath);
  return result.when(
    success: (nodes) => nodes,
    failure: (f) => throw Exception(f.userMessage),
  );
});

/// Reads a file's content.
final fileContentProvider =
    FutureProvider.family<String, String>((ref, filePath) async {
  final useCase = ref.watch(openFileProvider);
  final result = await useCase(filePath);
  return result.when(
    success: (content) => content,
    failure: (f) => throw Exception(f.userMessage),
  );
});

// ---------------------------------------------------------------------------
// UI state providers
// ---------------------------------------------------------------------------

/// Which content panel is active.
enum ContentPanel { dashboard, fileViewer, diffViewer, incomingCommits }

final activePanelProvider = StateProvider<ContentPanel>(
  (_) => ContentPanel.dashboard,
);

/// The currently open file path (for the file viewer).
final openFilePathProvider = StateProvider<String?>((_) => null);

/// Whether the explorer sidebar is visible.
final explorerVisibleProvider = StateProvider<bool>((_) => true);

/// Whether the changes panel is visible in the sidebar.
final changesVisibleProvider = StateProvider<bool>((_) => false);

/// The user-selected locale override.
///
/// When `null`, the app follows the system locale.
final localeProvider = StateProvider<Locale?>((_) => null);

// ---------------------------------------------------------------------------
// Action providers (for operations that return results)
// ---------------------------------------------------------------------------

/// Performs a fetch and then refreshes status + incoming commits.
final fetchActionProvider = Provider((ref) {
  return () async {
    final useCase = ref.read(fetchRepositoryProvider);
    if (useCase == null) return null;
    final result = await useCase();
    ref.invalidate(statusProvider);
    ref.invalidate(incomingCommitsProvider);
    return result;
  };
});

/// Performs a safe pull and then refreshes all data.
final pullActionProvider = Provider((ref) {
  return () async {
    final useCase = ref.read(pullRepositorySafelyProvider);
    if (useCase == null) return null;
    final result = await useCase();
    ref.invalidate(statusProvider);
    ref.invalidate(incomingCommitsProvider);
    ref.invalidate(diffProvider);
    return result;
  };
});
