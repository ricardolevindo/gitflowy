import 'package:gitflowy/domain/entities/commit.dart';
import 'package:gitflowy/domain/entities/diff_result.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/shared/result.dart';

/// Abstraction over Git operations.
///
/// All Git interactions MUST go through this interface. This ensures:
/// - The UI never calls Git directly
/// - The implementation can be swapped (CLI → libgit2 → API)
/// - All operations are testable via mocks
abstract class GitRepository {
  /// Returns the current status of the repository.
  Future<Result<GitStatus>> getStatus();

  /// Fetches updates from the remote without modifying local files.
  Future<Result<void>> fetch();

  /// Pulls changes from the remote (fetch + merge).
  ///
  /// Callers should verify the repository is in a safe state before calling.
  /// Use [GitSafetyService] to check.
  Future<Result<void>> pull();

  /// Returns commits on the remote that are not yet in the local branch.
  Future<Result<List<Commit>>> getIncomingCommits();

  /// Returns the diff between the working tree and HEAD.
  Future<Result<DiffResult>> getDiff();

  /// Returns the diff between the local branch and its remote tracking branch.
  Future<Result<DiffResult>> getIncomingDiff();

  /// The path to the repository on disk.
  String get workingDirectory;
}
