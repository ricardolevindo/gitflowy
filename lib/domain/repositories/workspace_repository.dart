import 'package:gitflowy/domain/entities/workspace.dart';
import 'package:gitflowy/shared/result.dart';

/// Abstraction over workspace persistence.
///
/// Handles saving/loading the list of repositories the user has added.
abstract class WorkspaceRepository {
  Future<Result<Workspace>> load();
  Future<Result<void>> save(Workspace workspace);
}
