/// A discriminated union representing either a success [T] or a [Failure].
///
/// Inspired by functional programming's Either type, this provides
/// a type-safe way to handle operations that can fail without exceptions.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  }) {
    switch (this) {
      case Success<T>(:final data):
        return success(data);
      case Failure<T>(failure: final f):
        return failure(f);
    }
  }

  T? get dataOrNull => switch (this) {
    Success<T>(:final data) => data,
    Failure<T>() => null,
  };
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.failure);
  final AppFailure failure;
}

/// Base failure class for the application.
sealed class AppFailure {
  const AppFailure(this.message);
  final String message;

  /// Returns a user-friendly message suitable for display in the UI.
  String get userMessage;
}

class GitFailure extends AppFailure {
  const GitFailure(super.message);

  @override
  String get userMessage => message;
}

class GitNotInstalledFailure extends AppFailure {
  const GitNotInstalledFailure() : super('Git is not installed or not in PATH');

  @override
  String get userMessage =>
      'Git is not installed on this computer. Please install Git and try again.';
}

class NotAGitRepositoryFailure extends AppFailure {
  const NotAGitRepositoryFailure(String path)
      : super('Not a git repository: $path');

  @override
  String get userMessage =>
      'This folder is not a Git project. Please open a folder that contains a Git repository.';
}

class NoRemoteConfiguredFailure extends AppFailure {
  const NoRemoteConfiguredFailure()
      : super('No remote configured for this repository');

  @override
  String get userMessage =>
      'This project is not connected to a remote server. '
      'You need to set up a remote before you can fetch or sync changes.';
}

class NetworkFailure extends AppFailure {
  const NetworkFailure() : super('Network error during git operation');

  @override
  String get userMessage =>
      'Could not connect to the remote server. Please check your internet connection.';
}

class UncommittedChangesFailure extends AppFailure {
  const UncommittedChangesFailure()
      : super('Cannot pull with uncommitted changes');

  @override
  String get userMessage =>
      'You have local changes that are not saved (committed). '
      'Please commit or stash your changes before syncing.';
}

class MergeConflictFailure extends AppFailure {
  const MergeConflictFailure()
      : super('Repository has unresolved merge conflicts');

  @override
  String get userMessage =>
      'There are file conflicts that need to be resolved before you can continue. '
      'Please resolve the conflicts and commit the result.';
}
