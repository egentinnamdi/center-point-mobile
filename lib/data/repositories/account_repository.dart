import '../../domain/models/account_profile.dart';

/// Repository providing account profile and verification state.
class AccountRepository {
  AccountProfile _currentProfile = const AccountProfile(
    id: 'usr_adebayo_01',
    fullName: 'Adebayo Ogunlesi',
    accountNumber: '0129481029',
    balanceKobo: 48245000, // ₦482,450.00
    accountType: AccountType.individual,
    verificationStatus: VerificationStatus.approved,
  );

  AccountProfile get currentProfile => _currentProfile;

  void updateVerificationStatus(VerificationStatus status) {
    _currentProfile = AccountProfile(
      id: _currentProfile.id,
      fullName: _currentProfile.fullName,
      accountNumber: _currentProfile.accountNumber,
      balanceKobo: _currentProfile.balanceKobo,
      accountType: _currentProfile.accountType,
      verificationStatus: status,
      businessName: _currentProfile.businessName,
    );
  }
}
