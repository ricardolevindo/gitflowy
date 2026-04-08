import 'package:gitflowy/domain/entities/git_status.dart';

/// Service that evaluates whether Git operations are safe to perform.
///
/// This is pure domain logic — no IO, no Git commands.
/// It operates solely on domain entities to make safety decisions.
class GitSafetyService {
  const GitSafetyService();

  /// Checks whether it is safe to pull from the remote.
  ///
  /// Returns a [PullSafetyCheck] describing whether the operation
  /// can proceed and why not if it cannot.
  PullSafetyCheck canPull(GitStatus status) {
    if (status.hasConflicts) {
      return PullSafetyCheck.blocked(
        reason: PullBlockReason.mergeConflicts,
        message: 'There are file conflicts that need to be resolved first. '
            'Please fix the ${status.conflictedFiles.length} conflicting file(s) '
            'before syncing.',
      );
    }

    if (status.hasUncommittedChanges) {
      final modifiedCount =
          status.unstagedChanges.length + status.stagedChanges.length;
      return PullSafetyCheck.blocked(
        reason: PullBlockReason.uncommittedChanges,
        message: 'You have $modifiedCount file(s) with unsaved changes. '
            'Please commit your changes before syncing with the remote.',
      );
    }

    if (!status.isBehind) {
      return PullSafetyCheck.safe(
        message: 'Your branch is already up to date.',
      );
    }

    return PullSafetyCheck.safe(
      message: 'Ready to sync ${status.behindCount} update(s) from the remote.',
    );
  }
}

/// Result of a pull safety check.
class PullSafetyCheck {
  const PullSafetyCheck._({
    required this.isSafe,
    required this.message,
    this.reason,
  });

  factory PullSafetyCheck.safe({required String message}) =>
      PullSafetyCheck._(isSafe: true, message: message);

  factory PullSafetyCheck.blocked({
    required PullBlockReason reason,
    required String message,
  }) =>
      PullSafetyCheck._(isSafe: false, message: message, reason: reason);

  final bool isSafe;
  final String message;
  final PullBlockReason? reason;
}

enum PullBlockReason {
  uncommittedChanges,
  mergeConflicts,
}
