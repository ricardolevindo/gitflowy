import 'dart:io';

import 'package:gitflowy/domain/entities/repository.dart';
import 'package:gitflowy/domain/entities/workspace.dart';
import 'package:gitflowy/shared/result.dart';

/// Adds a new repository to the workspace.
///
/// Validates that the path exists and contains a .git directory
/// before adding.
class AddRepository {
  const AddRepository();

  Result<Workspace> call(Workspace workspace, String localPath) {
    final dir = Directory(localPath);
    if (!dir.existsSync()) {
      return Failure(GitFailure('Folder does not exist: $localPath'));
    }

    final gitDir = Directory('$localPath/.git');
    if (!gitDir.existsSync()) {
      return Failure(NotAGitRepositoryFailure(localPath));
    }

    if (workspace.repositories.any((r) => r.path == localPath)) {
      return Failure(
        const GitFailure('This repository is already in your workspace.'),
      );
    }

    final repo = Repository.fromPath(localPath);
    return Success(workspace.addRepository(repo));
  }
}
