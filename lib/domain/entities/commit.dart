import 'package:gitflowy/domain/value_objects/commit_hash.dart';

/// Represents a single Git commit.
class Commit {
  const Commit({
    required this.hash,
    required this.message,
    required this.author,
    required this.date,
  });

  final CommitHash hash;
  final String message;
  final String author;
  final DateTime date;

  /// The first line of the commit message (summary).
  String get summary {
    final firstLine = message.split('\n').first;
    return firstLine.length > 120
        ? '${firstLine.substring(0, 117)}...'
        : firstLine;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Commit &&
          runtimeType == other.runtimeType &&
          hash == other.hash;

  @override
  int get hashCode => hash.hashCode;

  @override
  String toString() => 'Commit(${hash.short}: $summary)';
}
