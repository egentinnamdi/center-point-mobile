import '../../../../core/network/api_endpoints.dart';
import '../../../onboarding/domain/entities/account_type.dart';
import '../../domain/entities/verification_status.dart';
import '../models/account_profile_model.dart';

/// Remote data source boundary for account endpoints ([ApiEndpoints.accountProfile]).
abstract interface class AccountRemoteDataSource {
  Future<AccountProfileModel> fetchAccountProfile();

  Future<AccountProfileModel> updateVerificationStatus(
    VerificationStatus status,
  );
}

/// Frontend-only stub implementation of [AccountRemoteDataSource].
final class StubAccountRemoteDataSource implements AccountRemoteDataSource {
  AccountProfileModel _current = const AccountProfileModel(
    id: 'usr_adaeze_01',
    fullName: 'Adaeze Nwosu',
    accountNumber: '9012345678',
    balanceKobo: 18425000, // ₦184,250.00
    accountType: AccountType.individual,
    verificationStatus: VerificationStatus.pendingReview,
  );

  @override
  Future<AccountProfileModel> fetchAccountProfile() async {
    // TODO(backend-api): GET ${ApiEndpoints.accountProfile}
    final _ = ApiEndpoints.accountProfile;
    return _current;
  }

  @override
  Future<AccountProfileModel> updateVerificationStatus(
    VerificationStatus status,
  ) async {
    _current = AccountProfileModel(
      id: _current.id,
      fullName: _current.fullName,
      accountNumber: _current.accountNumber,
      balanceKobo: _current.balanceKobo,
      accountType: _current.accountType,
      verificationStatus: status,
      businessName: _current.businessName,
    );
    return _current;
  }
}
