import 'dart:convert';
import 'dart:io';

import 'package:gitflowy/domain/entities/repository.dart';
import 'package:gitflowy/domain/entities/workspace.dart';
import 'package:gitflowy/domain/repositories/workspace_repository.dart';
import 'package:gitflowy/shared/result.dart';

/// Persists workspace data to a JSON file in the user's home directory.
///
/// Stores the list of repository paths so they survive app restarts.
class LocalWorkspaceRepository implements WorkspaceRepository {
  LocalWorkspaceRepository({String? storagePath})
      : _storagePath = storagePath ?? _defaultPath();

  final String _storagePath;

  static String _defaultPath() {
    final home = Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        '.';
    return '$home/.gitflowy/workspace.json';
  }

  @override
  Future<Result<Workspace>> load() async {
    try {
      final file = File(_storagePath);
      if (!file.existsSync()) {
        return const Success(Workspace());
      }

      final jsonStr = await file.readAsString();
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final paths = (data['repositories'] as List<dynamic>?)
              ?.cast<String>() ??
          [];
      final selectedIndex = data['selectedIndex'] as int?;

      final repos = <Repository>[];
      for (final path in paths) {
        if (Directory('$path/.git').existsSync()) {
          repos.add(Repository.fromPath(path));
        }
      }

      return Success(Workspace(
        repositories: repos,
        selectedIndex: selectedIndex != null && selectedIndex < repos.length
            ? selectedIndex
            : (repos.isNotEmpty ? 0 : null),
      ));
    } catch (e) {
      return Failure(GitFailure('Failed to load workspace: $e'));
    }
  }

  @override
  Future<Result<void>> save(Workspace workspace) async {
    try {
      final file = File(_storagePath);
      await file.parent.create(recursive: true);

      final data = {
        'repositories': workspace.repositories.map((r) => r.path).toList(),
        'selectedIndex': workspace.selectedIndex,
      };

      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
      );
      return const Success(null);
    } catch (e) {
      return Failure(GitFailure('Failed to save workspace: $e'));
    }
  }
}
