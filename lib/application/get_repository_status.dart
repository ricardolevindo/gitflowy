import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Retrieves the current repository status.
///
/// This is the primary use case for the dashboard — it provides
/// all the information needed to display the repository state.
class GetRepositoryStatus {
  const GetRepositoryStatus({required this.repository});

  final GitRepository repository;

  Future<Result<GitStatus>> call() => repository.getStatus();
}
