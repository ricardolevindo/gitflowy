/// Represents a validated Git branch name.
///
/// Branch names follow Git's naming rules:
/// - Cannot contain spaces, ~, ^, :, ?, *, [, \
/// - Cannot start with - or end with .lock
/// - Cannot contain consecutive dots (..)
class BranchName {
  BranchName(this.value) {
    if (!_isValid(value)) {
      throw ArgumentError('Invalid branch name: $value');
    }
  }

  final String value;

  /// The local name without the remote prefix (e.g., "main" from "origin/main").
  String get localName {
    final parts = value.split('/');
    return parts.length > 1 ? parts.sublist(1).join('/') : value;
  }

  /// Whether this branch name includes a remote prefix.
  bool get hasRemotePrefix => value.contains('/');

  static bool _isValid(String name) {
    if (name.isEmpty) return false;
    if (name.startsWith('-')) return false;
    if (name.endsWith('.lock')) return false;
    if (name.contains('..')) return false;
    if (RegExp(r'[\s~^:?*\[\]\\]').hasMatch(name)) return false;
    return true;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BranchName &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
