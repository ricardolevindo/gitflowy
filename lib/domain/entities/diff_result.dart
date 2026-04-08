/// Represents the result of a diff operation.
class DiffResult {
  const DiffResult({required this.files});

  final List<FileDiff> files;

  int get totalAdditions => files.fold(0, (sum, f) => sum + f.additions);
  int get totalDeletions => files.fold(0, (sum, f) => sum + f.deletions);
  bool get isEmpty => files.isEmpty;

  @override
  String toString() =>
      'DiffResult(${files.length} files, +$totalAdditions -$totalDeletions)';
}

/// Represents the diff for a single file.
class FileDiff {
  const FileDiff({
    required this.path,
    required this.hunks,
    this.oldPath,
    this.isBinary = false,
  });

  final String path;
  final String? oldPath;
  final List<DiffHunk> hunks;
  final bool isBinary;

  int get additions =>
      hunks.fold(0, (sum, h) => sum + h.lines.where((l) => l.isAddition).length);

  int get deletions =>
      hunks.fold(0, (sum, h) => sum + h.lines.where((l) => l.isDeletion).length);

  String get fileName => path.split('/').last;

  @override
  String toString() => 'FileDiff($path, +$additions -$deletions)';
}

/// A contiguous block of changes within a file diff.
class DiffHunk {
  const DiffHunk({
    required this.header,
    required this.lines,
  });

  final String header;
  final List<DiffLine> lines;
}

/// A single line within a diff hunk.
class DiffLine {
  const DiffLine({
    required this.content,
    required this.type,
    this.oldLineNumber,
    this.newLineNumber,
  });

  final String content;
  final DiffLineType type;
  final int? oldLineNumber;
  final int? newLineNumber;

  bool get isAddition => type == DiffLineType.addition;
  bool get isDeletion => type == DiffLineType.deletion;
  bool get isContext => type == DiffLineType.context;
}

enum DiffLineType {
  context,
  addition,
  deletion,
}
