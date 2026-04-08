import 'package:gitflowy/domain/entities/workspace.dart';

/// Removes a repository from the workspace by path.
class RemoveRepository {
  const RemoveRepository();

  Workspace call(Workspace workspace, String repositoryPath) {
    return workspace.removeRepository(repositoryPath);
  }
}
