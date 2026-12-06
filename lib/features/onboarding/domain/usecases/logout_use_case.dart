import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../repositories/onboarding_repository.dart';

/// Revokes the active session on the backend and clears locally cached tokens.
final class LogoutUseCase implements UseCase<void, NoParams> {
  const LogoutUseCase(this.repository);

  final OnboardingRepository repository;

  @override
  Future<Result<void>> call(NoParams params) {
    return repository.logout();
  }
}
