import 'package:gitflowy/domain/entities/file_change.dart';
import 'package:gitflowy/domain/value_objects/branch_name.dart';

/// Represents the current status of a Git repository.
///
/// Contains information about the working tree, staging area,
/// and relationship with the remote tracking branch.
class GitStatus {
  const GitStatus({
    required this.currentBranch,
    required this.changes,
    this.aheadCount = 0,
    this.behindCount = 0,
    this.trackingBranch,
  });

  final BranchName currentBranch;
  final List<FileChange> changes;
  final int aheadCount;
  final int behindCount;
  final BranchName? trackingBranch;

  /// Files that have been staged for commit.
  List<FileChange> get stagedChanges =>
      changes.where((c) => c.stage == FileChangeStage.staged).toList();

  /// Files that have been modified but not staged.
  List<FileChange> get unstagedChanges =>
      changes.where((c) => c.stage == FileChangeStage.unstaged).toList();

  /// New files not tracked by Git.
  List<FileChange> get untrackedFiles =>
      changes.where((c) => c.stage == FileChangeStage.untracked).toList();

  /// Files with merge conflicts.
  List<FileChange> get conflictedFiles =>
      changes.where((c) => c.isConflicted).toList();

  /// Whether the working tree is clean (no changes at all).
  bool get isClean => changes.isEmpty;

  /// Whether there are any uncommitted changes (staged or unstaged).
  bool get hasUncommittedChanges =>
      stagedChanges.isNotEmpty || unstagedChanges.isNotEmpty;

  /// Whether there are unresolved merge conflicts.
  bool get hasConflicts => conflictedFiles.isNotEmpty;

  /// Whether the local branch is behind the remote.
  bool get isBehind => behindCount > 0;

  /// Whether the local branch is ahead of the remote.
  bool get isAhead => aheadCount > 0;

  /// Whether both ahead and behind (diverged).
  bool get isDiverged => isAhead && isBehind;

  /// A human-readable summary of the sync state.
  String get syncSummary {
    if (trackingBranch == null) return 'No remote tracking branch';
    if (isDiverged) {
      return 'Your branch has diverged: '
          '$aheadCount local change(s) and $behindCount remote change(s)';
    }
    if (isAhead) {
      return 'You have $aheadCount change(s) not yet pushed';
    }
    if (isBehind) {
      return 'Your branch is behind by $behindCount update(s)';
    }
    return 'Your branch is up to date';
  }

  /// A human-readable summary of working tree status.
  String get workingTreeSummary {
    if (isClean) return 'All files are saved and committed';
    final parts = <String>[];
    if (stagedChanges.isNotEmpty) {
      parts.add('${stagedChanges.length} file(s) ready to commit');
    }
    if (unstagedChanges.isNotEmpty) {
      parts.add('${unstagedChanges.length} file(s) with unsaved changes');
    }
    if (untrackedFiles.isNotEmpty) {
      parts.add('${untrackedFiles.length} new file(s) not tracked');
    }
    if (conflictedFiles.isNotEmpty) {
      parts.add('${conflictedFiles.length} file(s) with conflicts');
    }
    return parts.join(' · ');
  }

  @override
  String toString() =>
      'GitStatus(branch=${currentBranch.value}, changes=${changes.length})';
}
