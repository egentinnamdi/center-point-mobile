import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/account_profile.dart';
import '../repositories/account_repository.dart';

/// Retrieves the signed-in user's account profile and PND status.
final class GetAccountProfileUseCase
    implements UseCase<AccountProfile, NoParams> {
  const GetAccountProfileUseCase(this.repository);

  final AccountRepository repository;

  @override
  Future<Result<AccountProfile>> call(NoParams params) {
    return repository.getAccountProfile();
  }
}
