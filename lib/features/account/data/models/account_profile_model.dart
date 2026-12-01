import '../../../onboarding/domain/entities/account_type.dart';
import '../../domain/entities/account_profile.dart';
import '../../domain/entities/verification_status.dart';

/// Data-layer DTO for `GET /v1/accounts/me`.
final class AccountProfileModel {
  const AccountProfileModel({
    required this.id,
    required this.fullName,
    required this.accountNumber,
    required this.balanceKobo,
    required this.accountType,
    required this.verificationStatus,
    this.businessName,
  });

  factory AccountProfileModel.fromJson(Map<String, dynamic> json) {
    return AccountProfileModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      accountNumber: json['account_number'] as String,
      balanceKobo: json['balance_kobo'] as int? ?? 0,
      accountType: (json['account_type'] as String?) == 'business'
          ? AccountType.business
          : AccountType.individual,
      verificationStatus: switch (json['verification_status'] as String?) {
        'pending_review' => VerificationStatus.pendingReview,
        'action_needed' => VerificationStatus.actionNeeded,
        'approved' => VerificationStatus.approved,
        _ => VerificationStatus.unverified,
      },
      businessName: json['business_name'] as String?,
    );
  }

  final String id;
  final String fullName;
  final String accountNumber;
  final int balanceKobo;
  final AccountType accountType;
  final VerificationStatus verificationStatus;
  final String? businessName;

  AccountProfile toEntity() => AccountProfile(
        id: id,
        fullName: fullName,
        accountNumber: accountNumber,
        balanceKobo: balanceKobo,
        accountType: accountType,
        verificationStatus: verificationStatus,
        businessName: businessName,
      );
}
