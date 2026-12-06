import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/cp_api_client.dart';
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

/// Live HTTP implementation backed by `GET /v1/accounts/me`.
final class HttpAccountRemoteDataSource implements AccountRemoteDataSource {
  HttpAccountRemoteDataSource({required this.apiClient});

  final CpApiClient apiClient;

  @override
  Future<AccountProfileModel> fetchAccountProfile() async {
    final data = await apiClient.getJson(
      ApiEndpoints.accountProfile,
      authMode: ApiAuthMode.session,
    );
    final user = data['user'] as Map<String, dynamic>? ?? const {};
    final account = data['account'] as Map<String, dynamic>? ?? const {};

    final firstName = (user['firstName'] as String? ?? '').trim();
    final lastName = (user['lastName'] as String? ?? '').trim();
    final accountName = (account['accountName'] as String? ?? '').trim();
    final fullName = '$firstName $lastName'.trim().isNotEmpty
        ? '$firstName $lastName'.trim()
        : (accountName.isNotEmpty ? accountName : 'Center Point Account');

    final accountTypeStr = (user['accountType'] as String?) ?? 'individual';
    final kycStatusStr = (user['kycStatus'] as String?) ?? 'pnd_review';
    final pndActive = account['pndActive'] as bool? ?? true;

    final status = switch (kycStatusStr) {
      'verified' when !pndActive => VerificationStatus.approved,
      'action_needed' => VerificationStatus.actionNeeded,
      'rejected' => VerificationStatus.unverified,
      _ => VerificationStatus.pendingReview,
    };

    return AccountProfileModel(
      id: (user['id'] as String?) ?? '',
      fullName: fullName,
      accountNumber: (account['accountNumber'] as String?) ?? '',
      balanceKobo: (account['balanceKobo'] as num?)?.toInt() ?? 0,
      accountType: accountTypeStr == 'business'
          ? AccountType.business
          : AccountType.individual,
      verificationStatus: status,
      businessName: accountTypeStr == 'business' ? accountName : null,
    );
  }

  @override
  Future<AccountProfileModel> updateVerificationStatus(
    VerificationStatus status,
  ) async {
    // Verification status can only be changed by Compliance Admins on the server.
    return fetchAccountProfile();
  }
}

/// Frontend-only stub implementation of [AccountRemoteDataSource] (used in widget tests).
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
