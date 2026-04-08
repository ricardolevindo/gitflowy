import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Fetches updates from the remote without modifying local files.
///
/// This is always a safe operation — it only downloads new data
/// and updates the remote tracking branches.
class FetchRepository {
  const FetchRepository({required this.repository});

  final GitRepository repository;

  Future<Result<void>> call() => repository.fetch();
}
