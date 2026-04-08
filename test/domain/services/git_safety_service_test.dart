import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/domain/entities/file_change.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/services/git_safety_service.dart';
import 'package:gitflowy/domain/value_objects/branch_name.dart';

void main() {
  late GitSafetyService service;

  setUp(() {
    service = const GitSafetyService();
  });

  GitStatus createStatus({
    List<FileChange> changes = const [],
    int behindCount = 0,
  }) {
    return GitStatus(
      currentBranch: BranchName('main'),
      changes: changes,
      behindCount: behindCount,
      trackingBranch: BranchName('origin/main'),
    );
  }

  group('GitSafetyService.canPull', () {
    test('blocks pull when there are merge conflicts', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'file.dart',
          type: FileChangeType.conflicted,
          stage: FileChangeStage.unstaged,
        ),
      ]);

      final check = service.canPull(status);

      expect(check.isSafe, isFalse);
      expect(check.reason, PullBlockReason.mergeConflicts);
      expect(check.message, contains('conflicts'));
    });

    test('blocks pull when there are uncommitted changes', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'file.dart',
          type: FileChangeType.modified,
          stage: FileChangeStage.unstaged,
        ),
      ]);

      final check = service.canPull(status);

      expect(check.isSafe, isFalse);
      expect(check.reason, PullBlockReason.uncommittedChanges);
      expect(check.message, contains('unsaved changes'));
    });

    test('blocks pull when there are staged changes', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'file.dart',
          type: FileChangeType.added,
          stage: FileChangeStage.staged,
        ),
      ]);

      final check = service.canPull(status);

      expect(check.isSafe, isFalse);
      expect(check.reason, PullBlockReason.uncommittedChanges);
    });

    test('allows pull when working tree is clean', () {
      final status = createStatus(behindCount: 3);

      final check = service.canPull(status);

      expect(check.isSafe, isTrue);
      expect(check.message, contains('3'));
    });

    test('allows pull when already up to date', () {
      final status = createStatus();

      final check = service.canPull(status);

      expect(check.isSafe, isTrue);
      expect(check.message, contains('up to date'));
    });

    test('allows pull when only untracked files exist', () {
      final status = createStatus(
        behindCount: 1,
        changes: [
          const FileChange(
            path: 'newfile.dart',
            type: FileChangeType.untracked,
            stage: FileChangeStage.untracked,
          ),
        ],
      );

      final check = service.canPull(status);

      expect(check.isSafe, isTrue);
    });

    test('conflicts take priority over uncommitted changes', () {
      final status = createStatus(changes: [
        const FileChange(
          path: 'conflict.dart',
          type: FileChangeType.conflicted,
          stage: FileChangeStage.unstaged,
        ),
        const FileChange(
          path: 'modified.dart',
          type: FileChangeType.modified,
          stage: FileChangeStage.unstaged,
        ),
      ]);

      final check = service.canPull(status);

      expect(check.reason, PullBlockReason.mergeConflicts);
    });
  });
}
