import 'package:gitflowy/domain/value_objects/branch_name.dart';

/// Represents a Git repository on disk.
class Repository {
  const Repository({
    required this.path,
    required this.name,
    this.currentBranch,
  });

  final String path;
  final String name;
  final BranchName? currentBranch;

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
