import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/value_objects/branch_name.dart';

/// Represents a Git repository on disk.
class Repository {
  const Repository({
    required this.id,
    required this.path,
    required this.name,
    this.currentBranch,
    this.status,
  });

  /// Creates a Repository from a local path, deriving id and name.
  factory Repository.fromPath(String localPath) {
    final name = localPath.split('/').last.split('\\').last;
    return Repository(
      id: localPath,
      path: localPath,
      name: name,
    );
  }

  /// Unique identifier (uses localPath).
  final String id;
  final String path;
  final String name;
  final BranchName? currentBranch;
  final GitStatus? status;

  Repository copyWith({
    BranchName? currentBranch,
    GitStatus? status,
  }) {
    return Repository(
      id: id,
      path: path,
      name: name,
      currentBranch: currentBranch ?? this.currentBranch,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Repository &&
          runtimeType == other.runtimeType &&
          path == other.path;

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() => 'Repository($name @ $path)';
}
