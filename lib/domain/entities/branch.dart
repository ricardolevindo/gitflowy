import 'package:gitflowy/domain/value_objects/branch_name.dart';

/// Represents a Git branch.
class Branch {
  const Branch({
    required this.name,
    required this.isLocal,
    this.trackingBranch,
    this.isCurrent = false,
  });

  final BranchName name;
  final bool isLocal;
  final BranchName? trackingBranch;
  final bool isCurrent;

  bool get isRemote => !isLocal;
  bool get hasTracking => trackingBranch != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Branch &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          isLocal == other.isLocal;

  @override
  int get hashCode => Object.hash(name, isLocal);

  @override
  String toString() => 'Branch(${name.value}, local=$isLocal)';
}
