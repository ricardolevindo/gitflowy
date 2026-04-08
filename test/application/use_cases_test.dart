import 'package:flutter_test/flutter_test.dart';
import 'package:gitflowy/domain/entities/commit.dart';
import 'package:gitflowy/domain/entities/diff_result.dart';
import 'package:gitflowy/domain/entities/git_status.dart';
import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/domain/services/git_safety_service.dart';
import 'package:gitflowy/domain/value_objects/branch_name.dart';
import 'package:gitflowy/domain/entities/file_change.dart';
import 'package:gitflowy/application/fetch_repository.dart';
import 'package:gitflowy/application/get_repository_status.dart';
import 'package:gitflowy/application/pull_repository_safely.dart';
import 'package:gitflowy/shared/result.dart';

// ---------------------------------------------------------------------------
// Mock implementation of GitRepository for testing
// ---------------------------------------------------------------------------

class MockGitRepository implements GitRepository {
  MockGitRepository({
    this.statusResult,
    this.fetchResult,
    this.pullResult,
    this.incomingCommitsResult,
    this.diffResult,
    this.incomingDiffResult,
    this.workingDirectory = '/mock/repo',
  });

  Result<GitStatus>? statusResult;
  Result<void>? fetchResult;
  Result<void>? pullResult;
  Result<List<Commit>>? incomingCommitsResult;
  Result<DiffResult>? diffResult;
  Result<DiffResult>? incomingDiffResult;

  @override
  final String workingDirectory;

  int fetchCallCount = 0;
  int pullCallCount = 0;

  @override
  Future<Result<GitStatus>> getStatus() async =>
      statusResult ?? Success(_defaultStatus);

  @override
  Future<Result<void>> fetch() async {
    fetchCallCount++;
    return fetchResult ?? const Success(null);
  }

  @override
  Future<Result<void>> pull() async {
    pullCallCount++;
    return pullResult ?? const Success(null);
  }

  @override
  Future<Result<List<Commit>>> getIncomingCommits() async =>
      incomingCommitsResult ?? const Success([]);

  @override
  Future<Result<DiffResult>> getDiff() async =>
      diffResult ?? const Success(DiffResult(files: []));

  @override
  Future<Result<DiffResult>> getIncomingDiff() async =>
      incomingDiffResult ?? const Success(DiffResult(files: []));

  static final _defaultStatus = GitStatus(
    currentBranch: BranchName('main'),
    changes: [],
    trackingBranch: BranchName('origin/main'),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('FetchRepository', () {
    test('delegates to GitRepository.fetch', () async {
      final mockRepo = MockGitRepository();
      final useCase = FetchRepository(repository: mockRepo);

      final result = await useCase();

      expect(result.isSuccess, isTrue);
      expect(mockRepo.fetchCallCount, 1);
    });

    test('propagates failures', () async {
      final mockRepo = MockGitRepository(
        fetchResult: const Failure(NetworkFailure()),
      );
      final useCase = FetchRepository(repository: mockRepo);

      final result = await useCase();

      expect(result.isFailure, isTrue);
    });
  });

  group('GetRepositoryStatus', () {
    test('returns status from repository', () async {
      final expectedStatus = GitStatus(
        currentBranch: BranchName('develop'),
        changes: [
          const FileChange(
            path: 'lib/main.dart',
            type: FileChangeType.modified,
            stage: FileChangeStage.unstaged,
          ),
        ],
        behindCount: 2,
        trackingBranch: BranchName('origin/develop'),
      );
      final mockRepo = MockGitRepository(
        statusResult: Success(expectedStatus),
      );
      final useCase = GetRepositoryStatus(repository: mockRepo);

      final result = await useCase();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, expectedStatus);
    });
  });

  group('PullRepositorySafely', () {
    late MockGitRepository mockRepo;
    late PullRepositorySafely useCase;

    setUp(() {
      mockRepo = MockGitRepository();
      useCase = PullRepositorySafely(
        repository: mockRepo,
        safetyService: const GitSafetyService(),
      );
    });

    test('blocks pull when there are uncommitted changes', () async {
      mockRepo.statusResult = Success(GitStatus(
        currentBranch: BranchName('main'),
        changes: [
          const FileChange(
            path: 'file.dart',
            type: FileChangeType.modified,
            stage: FileChangeStage.unstaged,
          ),
        ],
        behindCount: 1,
        trackingBranch: BranchName('origin/main'),
      ));

      final result = await useCase();

      expect(result.isSuccess, isTrue);
      final outcome = result.dataOrNull!;
      expect(outcome.wasBlocked, isTrue);
      expect(outcome.didPull, isFalse);
      expect(mockRepo.pullCallCount, 0);
    });

    test('skips pull when already up to date', () async {
      mockRepo.statusResult = Success(GitStatus(
        currentBranch: BranchName('main'),
        changes: [],
        behindCount: 0,
        trackingBranch: BranchName('origin/main'),
      ));

      final result = await useCase();

      expect(result.isSuccess, isTrue);
      final outcome = result.dataOrNull!;
      expect(outcome.wasBlocked, isFalse);
      expect(outcome.didPull, isFalse);
      expect(mockRepo.pullCallCount, 0);
    });

    test('performs pull when safe and behind', () async {
      mockRepo.statusResult = Success(GitStatus(
        currentBranch: BranchName('main'),
        changes: [],
        behindCount: 3,
        trackingBranch: BranchName('origin/main'),
      ));

      final result = await useCase();

      expect(result.isSuccess, isTrue);
      final outcome = result.dataOrNull!;
      expect(outcome.wasBlocked, isFalse);
      expect(outcome.didPull, isTrue);
      expect(mockRepo.pullCallCount, 1);
      expect(outcome.message, contains('3'));
    });

    test('propagates status fetch failure', () async {
      mockRepo.statusResult = const Failure(
        NetworkFailure(),
      );

      final result = await useCase();

      expect(result.isFailure, isTrue);
    });

    test('propagates pull failure', () async {
      mockRepo.statusResult = Success(GitStatus(
        currentBranch: BranchName('main'),
        changes: [],
        behindCount: 1,
        trackingBranch: BranchName('origin/main'),
      ));
      mockRepo.pullResult = const Failure(
        GitFailure('pull failed'),
      );

      final result = await useCase();

      expect(result.isFailure, isTrue);
    });
  });
}
