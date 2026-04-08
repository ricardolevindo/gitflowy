/// The type of change applied to a file.
enum FileChangeType {
  modified,
  added,
  deleted,
  renamed,
  copied,
  untracked,
  conflicted;

  /// A human-readable label for this change type.
  String get label => switch (this) {
    modified => 'Modified',
    added => 'Added',
    deleted => 'Deleted',
    renamed => 'Renamed',
    copied => 'Copied',
    untracked => 'New (untracked)',
    conflicted => 'Conflict',
  };

  /// A short symbol for compact display.
  String get symbol => switch (this) {
    modified => 'M',
    added => 'A',
    deleted => 'D',
    renamed => 'R',
    copied => 'C',
    untracked => '?',
    conflicted => '!',
  };
}

/// Where a file change exists in the Git workflow.
enum FileChangeStage {
  staged,
  unstaged,
  untracked,
}

/// Represents a change to a single file in the repository.
class FileChange {
  const FileChange({
    required this.path,
    required this.type,
    required this.stage,
    this.oldPath,
  });

  final String path;
  final FileChangeType type;
  final FileChangeStage stage;

  /// The previous path, if the file was renamed or copied.
  final String? oldPath;

  /// The file name without directory.
  String get fileName => path.split('/').last;

  /// The directory containing this file.
  String get directory {
    final parts = path.split('/');
    return parts.length > 1
        ? parts.sublist(0, parts.length - 1).join('/')
        : '';
  }

  bool get isConflicted => type == FileChangeType.conflicted;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FileChange &&
          runtimeType == other.runtimeType &&
          path == other.path &&
          stage == other.stage;

  @override
  int get hashCode => Object.hash(path, stage);

  @override
  String toString() => 'FileChange(${type.symbol} $path)';
}
