import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/session_status.dart';
import '../repositories/onboarding_repository.dart';

/// Checks whether a valid bound session already exists on launch (`ONB-01`).
final class CheckSessionUseCase implements UseCase<SessionStatus, NoParams> {
  const CheckSessionUseCase(this.repository);

  final OnboardingRepository repository;

  @override
  Future<Result<SessionStatus>> call(NoParams params) {
    return repository.checkSession();
  }
}
