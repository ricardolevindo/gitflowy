import 'package:gitflowy/domain/entities/commit.dart';
import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Retrieves the list of commits on the remote that have not been
/// applied to the local branch yet.
///
/// The user should fetch first to ensure the remote tracking branch
/// is up to date.
class GetIncomingCommits {
  const GetIncomingCommits({required this.repository});

  final GitRepository repository;

  Future<Result<List<Commit>>> call() => repository.getIncomingCommits();
}
