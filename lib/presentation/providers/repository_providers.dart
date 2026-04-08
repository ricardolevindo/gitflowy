import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gitflowy/application/fetch_repository.dart';
import 'package:gitflowy/application/get_diff.dart';
import 'package:gitflowy/application/get_incoming_commits.dart';
import 'package:gitflowy/application/get_repository_status.dart';
import 'package:gitflowy/application/pull_repository_safely.dart';
import 'package:gitflowy/domain/entities/commit.dart';
import 'package:gitflowy/domain/entities/diff_result.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/domain/services/git_safety_service.dart';
import 'package:gitflowy/infrastructure/git_cli_repository.dart';


// ---------------------------------------------------------------------------
// Core providers
// ---------------------------------------------------------------------------

/// The path to the current repository.
/// Override this to point at a different repo.
final repositoryPathProvider = StateProvider<String>(
  (_) => Directory.current.path,
);

/// The [GitRepository] abstraction for the current path.
final gitRepositoryProvider = Provider<GitRepository>((ref) {
  final path = ref.watch(repositoryPathProvider);
  return GitCliRepository(workingDirectory: path);
});

/// Domain safety service — pure logic, no dependencies.
final gitSafetyServiceProvider = Provider((_) => const GitSafetyService());

// ---------------------------------------------------------------------------
// Use-case providers
// ---------------------------------------------------------------------------

final getRepositoryStatusProvider = Provider((ref) {
  return GetRepositoryStatus(repository: ref.watch(gitRepositoryProvider));
});

final fetchRepositoryProvider = Provider((ref) {
  return FetchRepository(repository: ref.watch(gitRepositoryProvider));
});

final pullRepositorySafelyProvider = Provider((ref) {
  return PullRepositorySafely(
    repository: ref.watch(gitRepositoryProvider),
    safetyService: ref.watch(gitSafetyServiceProvider),
  );
});

final getIncomingCommitsProvider = Provider((ref) {
  return GetIncomingCommits(repository: ref.watch(gitRepositoryProvider));
});

final getDiffProvider = Provider((ref) {
  return GetDiff(repository: ref.watch(gitRepositoryProvider));
});

// ---------------------------------------------------------------------------
// Async data providers
// ---------------------------------------------------------------------------

/// Repository status — auto-refreshes when invalidated.
final statusProvider = FutureProvider<GitStatus>((ref) async {
  final useCase = ref.watch(getRepositoryStatusProvider);
  final result = await useCase();
  return result.when(
    success: (status) => status,
    failure: (f) => throw Exception(f.userMessage),
  );
});

/// Incoming commits from the remote.
final incomingCommitsProvider = FutureProvider<List<Commit>>((ref) async {
  final useCase = ref.watch(getIncomingCommitsProvider);
  final result = await useCase();
  return result.when(
    success: (commits) => commits,
    failure: (f) => throw Exception(f.userMessage),
  );
});

/// Local diff (working tree changes).
final diffProvider = FutureProvider<DiffResult>((ref) async {
  final useCase = ref.watch(getDiffProvider);
  final result = await useCase();
  return result.when(
    success: (diff) => diff,
    failure: (f) => throw Exception(f.userMessage),
  );
});

// ---------------------------------------------------------------------------
// Action providers (for operations that return results)
// ---------------------------------------------------------------------------

/// Performs a fetch and then refreshes status + incoming commits.
final fetchActionProvider = Provider((ref) {
  return () async {
    final useCase = ref.read(fetchRepositoryProvider);
    final result = await useCase();
    // Invalidate dependent providers to trigger refresh
    ref.invalidate(statusProvider);
    ref.invalidate(incomingCommitsProvider);
    return result;
  };
});

/// Performs a safe pull and then refreshes all data.
final pullActionProvider = Provider((ref) {
  return () async {
    final useCase = ref.read(pullRepositorySafelyProvider);
    final result = await useCase();
    ref.invalidate(statusProvider);
    ref.invalidate(incomingCommitsProvider);
    ref.invalidate(diffProvider);
    return result;
  };
});
