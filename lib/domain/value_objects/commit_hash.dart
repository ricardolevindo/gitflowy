/// Represents a validated Git commit hash.
///
/// A commit hash is a 40-character hexadecimal string (full SHA-1)
/// or a shortened version (at least 7 characters).
class CommitHash {
  CommitHash(this.value) {
    if (!_isValid(value)) {
      throw ArgumentError('Invalid commit hash: $value');
    }
  }

  final String value;

  /// The short (7-character) representation of this hash.
  String get short => value.length >= 7 ? value.substring(0, 7) : value;

  static bool _isValid(String hash) {
    if (hash.length < 7 || hash.length > 40) return false;
    return RegExp(r'^[0-9a-fA-F]+$').hasMatch(hash);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommitHash &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => short;
}
