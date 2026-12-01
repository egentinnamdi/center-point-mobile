import '../../../../core/result/result.dart';
import '../entities/account_profile.dart';
import '../entities/verification_status.dart';

/// Pure-Dart domain repository contract for account profile & PND state.
abstract interface class AccountRepository {
  Future<Result<AccountProfile>> getAccountProfile();

  Future<Result<AccountProfile>> updateVerificationStatus(
    VerificationStatus status,
  );
}
