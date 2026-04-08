import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/entities/repository.dart';
import 'package:gitflowy/infrastructure/git_cli_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Refreshes a single repository by fetching its latest status.
///
/// Returns the updated Repository entity with current branch and status.
class RefreshRepository {
  const RefreshRepository();

  Future<Result<Repository>> call(Repository repo) async {
    final gitRepo = GitCliRepository(workingDirectory: repo.path);
    final result = await gitRepo.getStatus();
    return result.when(
      success: (GitStatus status) {
        return Success(repo.copyWith(
          currentBranch: status.currentBranch,
          status: status,
        ));
      },
      failure: (f) => Failure(f),
    );
  }
}
