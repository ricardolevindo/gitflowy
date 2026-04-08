import 'package:gitflowy/domain/repositories/git_repository.dart';
import 'package:gitflowy/domain/services/git_safety_service.dart';
import 'package:gitflowy/shared/result.dart';

/// Safely pulls changes from the remote.
///
/// This use case orchestrates the safety check + pull workflow:
/// 1. Get current status
/// 2. Run safety checks via [GitSafetyService]
/// 3. Only proceed with pull if safe
///
/// Returns a [PullResult] that describes what happened.
class PullRepositorySafely {
  const PullRepositorySafely({
    required this.repository,
    required this.safetyService,
  });

  final GitRepository repository;
  final GitSafetyService safetyService;

  Future<Result<PullOutcome>> call() async {
    // Step 1: Get current status
    final statusResult = await repository.getStatus();
    final status = statusResult.dataOrNull;
    if (status == null) {
      return statusResult.when(
        success: (_) => throw StateError('Unreachable'),
        failure: (f) => Failure(f),
      );
    }

    // Step 2: Safety check
    final safetyCheck = safetyService.canPull(status);
    if (!safetyCheck.isSafe) {
      return Success(PullOutcome(
        didPull: false,
        message: safetyCheck.message,
        wasBlocked: true,
      ));
    }

    // Step 3: If already up to date, skip the pull
    if (!status.isBehind) {
      return Success(PullOutcome(
        didPull: false,
        message: safetyCheck.message,
        wasBlocked: false,
      ));
    }

    // Step 4: Perform the pull
    final pullResult = await repository.pull();
    return pullResult.when(
      success: (_) => Success(PullOutcome(
        didPull: true,
        message: 'Successfully synced ${status.behindCount} update(s) '
            'from the remote.',
        wasBlocked: false,
      )),
      failure: (f) => Failure(f),
    );
  }
}

/// Describes the outcome of a safe pull operation.
class PullOutcome {
  const PullOutcome({
    required this.didPull,
    required this.message,
    required this.wasBlocked,
  });

  /// Whether a pull was actually performed.
  final bool didPull;

  /// A human-readable message describing what happened.
  final String message;

  /// Whether the operation was blocked by safety checks.
  final bool wasBlocked;
}
