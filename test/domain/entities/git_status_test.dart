import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/domain/entities/file_change.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/value_objects/branch_name.dart';

void main() {
  group('GitStatus', () {
    GitStatus createStatus({
      List<FileChange> changes = const [],
      int aheadCount = 0,
      int behindCount = 0,
    }) {
      return GitStatus(
        currentBranch: BranchName('main'),
        changes: changes,
        aheadCount: aheadCount,
        behindCount: behindCount,
        trackingBranch: BranchName('origin/main'),
      );
    }

    test('isClean returns true when no changes', () {
      final status = createStatus();
      expect(status.isClean, isTrue);
    });

    test('isClean returns false when there are changes', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'file.dart',
          type: FileChangeType.modified,
          stage: FileChangeStage.unstaged,
        ),
      ]);
      expect(status.isClean, isFalse);
    });

    test('hasUncommittedChanges detects staged changes', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'file.dart',
          type: FileChangeType.added,
          stage: FileChangeStage.staged,
        ),
      ]);
      expect(status.hasUncommittedChanges, isTrue);
    });

    test('hasUncommittedChanges detects unstaged changes', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'file.dart',
          type: FileChangeType.modified,
          stage: FileChangeStage.unstaged,
        ),
      ]);
      expect(status.hasUncommittedChanges, isTrue);
    });

    test('hasUncommittedChanges ignores untracked files', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'newfile.dart',
          type: FileChangeType.untracked,
          stage: FileChangeStage.untracked,
        ),
      ]);
      expect(status.hasUncommittedChanges, isFalse);
    });

    test('hasConflicts returns true when conflicted files exist', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'file.dart',
          type: FileChangeType.conflicted,
          stage: FileChangeStage.unstaged,
        ),
      ]);
      expect(status.hasConflicts, isTrue);
    });

    test('isBehind returns true when behind count > 0', () {
      final status = createStatus(behindCount: 3);
      expect(status.isBehind, isTrue);
    });

    test('isDiverged returns true when both ahead and behind', () {
      final status = createStatus(aheadCount: 2, behindCount: 3);
      expect(status.isDiverged, isTrue);
    });

    test('syncSummary shows correct message for up to date', () {
      final status = createStatus();
      expect(status.syncSummary, 'Your branch is up to date');
    });

    test('syncSummary shows correct message when behind', () {
      final status = createStatus(behindCount: 5);
      expect(status.syncSummary, 'Your branch is behind by 5 update(s)');
    });

    test('syncSummary shows correct message when ahead', () {
      final status = createStatus(aheadCount: 3);
      expect(
        status.syncSummary,
        'You have 3 change(s) not yet pushed',
      );
    });
  });
}
