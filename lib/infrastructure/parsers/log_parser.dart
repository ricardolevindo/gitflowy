import 'package:gitflowy/domain/entities/commit.dart';
import 'package:gitflowy/domain/value_objects/commit_hash.dart';

/// Parses the output of `git log` with a specific format into [Commit] objects.
///
/// Expected format per line: `<hash>|<author>|<timestamp>|<message>`
/// Use with: `git log --format=%H|%an|%at|%s`
class LogParser {
  const LogParser();

  static const String logFormat = '%H|%an|%at|%s';
  static const String _separator = '|';

  List<Commit> parse(String output) {
    if (output.trim().isEmpty) return [];

    return output
        .split('\n')
        .where((line) => line.isNotEmpty)
        .map(_parseLine)
        .whereType<Commit>()
        .toList();
  }

  Commit? _parseLine(String line) {
    final parts = line.split(_separator);
    if (parts.length < 4) return null;

    try {
      final hash = CommitHash(parts[0]);
      final author = parts[1];
      final timestamp = int.tryParse(parts[2]);
      // Message may contain the separator, so rejoin remaining parts
      final message = parts.sublist(3).join(_separator);

      if (timestamp == null) return null;

      return Commit(
        hash: hash,
        author: author,
        date: DateTime.fromMillisecondsSinceEpoch(timestamp * 1000),
        message: message,
      );
    } catch (_) {
      return null;
    }
  }
}
