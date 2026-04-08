import 'package:gitflowy/domain/entities/commit.dart';
import 'package:gitflowy/domain/entities/diff_result.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/infrastructure/git_command_runner.dart';
import 'package:gitflowy/infrastructure/parsers/diff_parser.dart';
import 'package:gitflowy/infrastructure/parsers/log_parser.dart';
import 'package:gitflowy/infrastructure/parsers/status_parser.dart';
import 'package:gitflowy/shared/result.dart';

/// Concrete implementation of [GitRepository] using the Git CLI.
///
/// Delegates command execution to [GitCommandRunner] and parses
/// raw output using dedicated parser classes.
class GitCliRepository implements GitRepository {
  GitCliRepository({
    required this.workingDirectory,
    GitCommandRunner? commandRunner,
    StatusParser? statusParser,
    LogParser? logParser,
    DiffParser? diffParser,
  })  : _runner = commandRunner ??
            GitCommandRunner(workingDirectory: workingDirectory),
        _statusParser = statusParser ?? const StatusParser(),
        _logParser = logParser ?? const LogParser(),
        _diffParser = diffParser ?? const DiffParser();

  @override
  final String workingDirectory;

  final GitCommandRunner _runner;
  final StatusParser _statusParser;
  final LogParser _logParser;
  final DiffParser _diffParser;

  @override
  Future<Result<GitStatus>> getStatus() async {
    final result = await _runner.run([
      'status',
      '--porcelain=v2',
      '--branch',
    ]);

    return result.when(
      success: (output) => Success(_statusParser.parse(output.stdout)),
      failure: (f) => Failure(f),
    );
  }

  @override
  Future<Result<void>> fetch() async {
    final result = await _runner.run(['fetch', '--prune']);

    return result.when(
      success: (_) => const Success(null),
      failure: (f) => Failure(f),
    );
  }

  @override
  Future<Result<void>> pull() async {
    final result = await _runner.run(['pull', '--ff-only']);

    return result.when(
      success: (_) => const Success(null),
      failure: (f) {
        if (f.message.contains('Not possible to fast-forward')) {
          return Failure(GitFailure(
            'Cannot sync automatically. The local and remote branches have diverged. '
            'Please ask a teammate for help resolving this.',
          ));
        }
        return Failure(f);
      },
    );
  }

  @override
  Future<Result<List<Commit>>> getIncomingCommits() async {
    // First ensure we have tracking info
    final statusResult = await getStatus();
    final tracking = statusResult.dataOrNull?.trackingBranch;

    if (tracking == null) {
      return const Success([]);
    }

    final result = await _runner.run([
      'log',
      '--format=${LogParser.logFormat}',
      'HEAD..${tracking.value}',
    ]);

    return result.when(
      success: (output) => Success(_logParser.parse(output.stdout)),
      failure: (f) => Failure(f),
    );
  }

  @override
  Future<Result<DiffResult>> getDiff() async {
    final result = await _runner.run(['diff']);

    return result.when(
      success: (output) => Success(_diffParser.parse(output.stdout)),
      failure: (f) => Failure(f),
    );
  }

  @override
  Future<Result<DiffResult>> getIncomingDiff() async {
    final statusResult = await getStatus();
    final tracking = statusResult.dataOrNull?.trackingBranch;

    if (tracking == null) {
      return const Success(DiffResult(files: []));
    }

    final result = await _runner.run([
      'diff',
      'HEAD...${tracking.value}',
    ]);

    return result.when(
      success: (output) => Success(_diffParser.parse(output.stdout)),
      failure: (f) => Failure(f),
    );
  }
}
