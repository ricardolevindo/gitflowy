import 'package:gitflowy/domain/entities/diff_result.dart';

/// Parses unified diff output from `git diff` into domain objects.
class DiffParser {
  const DiffParser();

  DiffResult parse(String output) {
    if (output.trim().isEmpty) {
      return const DiffResult(files: []);
    }

    final files = <FileDiff>[];
    final fileBlocks = _splitIntoFileBlocks(output);

    for (final block in fileBlocks) {
      final fileDiff = _parseFileBlock(block);
      if (fileDiff != null) {
        files.add(fileDiff);
      }
    }

    return DiffResult(files: files);
  }

  List<String> _splitIntoFileBlocks(String output) {
    final blocks = <String>[];
    final lines = output.split('\n');
    final buffer = StringBuffer();

    for (final line in lines) {
      if (line.startsWith('diff --git ') && buffer.isNotEmpty) {
        blocks.add(buffer.toString());
        buffer.clear();
      }
      buffer.writeln(line);
    }

    if (buffer.isNotEmpty) {
      blocks.add(buffer.toString());
    }

    return blocks;
  }

  FileDiff? _parseFileBlock(String block) {
    final lines = block.split('\n');
    if (lines.isEmpty) return null;

    String? path;
    String? oldPath;
    bool isBinary = false;
    final hunks = <DiffHunk>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      if (line.startsWith('diff --git ')) {
        final match = RegExp(r'diff --git a/(.+) b/(.+)').firstMatch(line);
        if (match != null) {
          oldPath = match.group(1);
          path = match.group(2);
        }
      } else if (line.startsWith('Binary files')) {
        isBinary = true;
      } else if (line.startsWith('@@')) {
        final hunkLines = <DiffLine>[];
        final header = line;

        final lineNums = _parseHunkHeader(header);
        int oldLine = lineNums.$1;
        int newLine = lineNums.$2;

        for (int j = i + 1; j < lines.length; j++) {
          final hunkLine = lines[j];
          if (hunkLine.startsWith('@@') || hunkLine.startsWith('diff --git ')) {
            break;
          }

          if (hunkLine.startsWith('+')) {
            hunkLines.add(DiffLine(
              content: hunkLine.substring(1),
              type: DiffLineType.addition,
              newLineNumber: newLine++,
            ));
          } else if (hunkLine.startsWith('-')) {
            hunkLines.add(DiffLine(
              content: hunkLine.substring(1),
              type: DiffLineType.deletion,
              oldLineNumber: oldLine++,
            ));
          } else if (hunkLine.startsWith(' ')) {
            hunkLines.add(DiffLine(
              content: hunkLine.substring(1),
              type: DiffLineType.context,
              oldLineNumber: oldLine++,
              newLineNumber: newLine++,
            ));
          }
        }

        if (hunkLines.isNotEmpty) {
          hunks.add(DiffHunk(header: header, lines: hunkLines));
        }
      }
    }

    if (path == null) return null;

    return FileDiff(
      path: path,
      oldPath: oldPath != path ? oldPath : null,
      hunks: hunks,
      isBinary: isBinary,
    );
  }

  (int, int) _parseHunkHeader(String header) {
    final match = RegExp(r'@@ -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@')
        .firstMatch(header);
    if (match != null) {
      return (int.parse(match.group(1)!), int.parse(match.group(2)!));
    }
    return (1, 1);
  }
}
