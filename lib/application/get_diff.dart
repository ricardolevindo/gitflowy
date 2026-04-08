import 'package:gitflowy/domain/entities/diff_result.dart';
import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Retrieves the diff of local changes (working tree vs HEAD).
class GetDiff {
  const GetDiff({required this.repository});

  final GitRepository repository;

  Future<Result<DiffResult>> call() => repository.getDiff();
}
