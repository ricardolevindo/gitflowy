import 'dart:io';

import 'package:gitflowy/shared/result.dart';

/// Low-level wrapper around `Process.run` for executing Git commands.
///
/// This is the ONLY place in the application that spawns processes.
/// All output parsing happens in dedicated parser classes.
class GitCommandRunner {
  const GitCommandRunner({required this.workingDirectory});

  final String workingDirectory;

  /// Executes a Git command and returns the raw output.
  ///
  /// Returns a [GitCommandResult] with stdout, stderr, and exit code.
  /// Translates process-level errors into domain failures.
  Future<Result<GitCommandOutput>> run(List<String> args) async {
    try {
      final result = await Process.run(
        'git',
        args,
        workingDirectory: workingDirectory,
      );

      final output = GitCommandOutput(
        stdout: (result.stdout as String).trim(),
        stderr: (result.stderr as String).trim(),
        exitCode: result.exitCode,
      );

      if (result.exitCode != 0) {
        final stderr = output.stderr.toLowerCase();

        if (stderr.contains('not a git repository')) {
          return Failure(NotAGitRepositoryFailure(workingDirectory));
        }
        if (stderr.contains('could not resolve host') ||
            stderr.contains('unable to access') ||
            stderr.contains('connection refused') ||
            stderr.contains('network is unreachable')) {
          return const Failure(NetworkFailure());
        }
        if (stderr.contains('no such remote')) {
          return const Failure(NoRemoteConfiguredFailure());
        }

        return Failure(GitFailure('Git error: ${output.stderr}'));
      }

      return Success(output);
    } on ProcessException catch (e) {
      if (e.message.contains('No such file or directory') ||
          e.message.contains('not found')) {
        return const Failure(GitNotInstalledFailure());
      }
      return Failure(GitFailure('Failed to run git: ${e.message}'));
    }
  }
}

/// Raw output from a Git CLI command.
class GitCommandOutput {
  const GitCommandOutput({
    required this.stdout,
    required this.stderr,
    required this.exitCode,
  });

  final String stdout;
  final String stderr;
  final int exitCode;

  bool get isSuccess => exitCode == 0;
  List<String> get stdoutLines =>
      stdout.isEmpty ? [] : stdout.split('\n');
}
