import 'package:gitflowy/domain/entities/file_change.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/value_objects/branch_name.dart';

/// Parses the output of `git status --porcelain=v2 --branch` into domain objects.
class StatusParser {
  const StatusParser();

  GitStatus parse(String output) {
    final lines = output.split('\n').where((l) => l.isNotEmpty).toList();

    BranchName? currentBranch;
    BranchName? trackingBranch;
    int aheadCount = 0;
    int behindCount = 0;
    final changes = <FileChange>[];

    for (final line in lines) {
      if (line.startsWith('# branch.head ')) {
        final branchName = line.substring('# branch.head '.length);
        if (branchName != '(detached)') {
          currentBranch = BranchName(branchName);
        }
      } else if (line.startsWith('# branch.upstream ')) {
        final upstream = line.substring('# branch.upstream '.length);
        trackingBranch = BranchName(upstream);
      } else if (line.startsWith('# branch.ab ')) {
        final ab = line.substring('# branch.ab '.length);
        final match = RegExp(r'\+(\d+) -(\d+)').firstMatch(ab);
        if (match != null) {
          aheadCount = int.parse(match.group(1)!);
          behindCount = int.parse(match.group(2)!);
        }
      } else if (line.startsWith('1 ') || line.startsWith('2 ')) {
        changes.addAll(_parseTrackedChange(line));
      } else if (line.startsWith('u ')) {
        changes.add(_parseConflictedChange(line));
      } else if (line.startsWith('? ')) {
        changes.add(_parseUntrackedChange(line));
      }
    }

    return GitStatus(
      currentBranch: currentBranch ?? BranchName('HEAD'),
      changes: changes,
      aheadCount: aheadCount,
      behindCount: behindCount,
      trackingBranch: trackingBranch,
    );
  }

  List<FileChange> _parseTrackedChange(String line) {
    final changes = <FileChange>[];
    final parts = line.split(' ');

    // Format: 1 XY sub mH mI mW hH hI path
    // or:     2 XY sub mH mI mW hH hI X### origPath\tpath
    if (parts.length < 9) return changes;

    final xy = parts[1];
    final indexStatus = xy[0];
    final workTreeStatus = xy[1];

    String path;
    String? oldPath;

    if (line.startsWith('2 ')) {
      // Rename/copy — path contains tab separator
      final pathPart = parts.sublist(9).join(' ');
      final tabIndex = pathPart.indexOf('\t');
      if (tabIndex != -1) {
        oldPath = pathPart.substring(0, tabIndex);
        path = pathPart.substring(tabIndex + 1);
      } else {
        path = pathPart;
      }
    } else {
      path = parts.sublist(8).join(' ');
    }

    // Index (staged) changes
    if (indexStatus != '.') {
      changes.add(FileChange(
        path: path,
        type: _mapStatusToType(indexStatus),
        stage: FileChangeStage.staged,
        oldPath: oldPath,
      ));
    }

    // Work tree (unstaged) changes
    if (workTreeStatus != '.') {
      changes.add(FileChange(
        path: path,
        type: _mapStatusToType(workTreeStatus),
        stage: FileChangeStage.unstaged,
        oldPath: oldPath,
      ));
    }

    return changes;
  }

  FileChange _parseConflictedChange(String line) {
    final parts = line.split(' ');
    final path = parts.length >= 11 ? parts.sublist(10).join(' ') : '';
    return FileChange(
      path: path,
      type: FileChangeType.conflicted,
      stage: FileChangeStage.unstaged,
    );
  }

  FileChange _parseUntrackedChange(String line) {
    final path = line.substring(2);
    return FileChange(
      path: path,
      type: FileChangeType.untracked,
      stage: FileChangeStage.untracked,
    );
  }

  FileChangeType _mapStatusToType(String code) => switch (code) {
    'M' => FileChangeType.modified,
    'A' => FileChangeType.added,
    'D' => FileChangeType.deleted,
    'R' => FileChangeType.renamed,
    'C' => FileChangeType.copied,
    _ => FileChangeType.modified,
  };
}
