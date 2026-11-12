/// Account type enumeration matching `ONB-03` (Individual vs Business).
enum AccountType {
  individual,
  business,
}

/// Account verification & PND (Post-No-Debit) status matching `PND-01..05`.
enum VerificationStatus {
  unverified,
  pendingReview, // PND active: credits allowed, debits blocked
  actionNeeded,
  approved, // Full access: PND lifted
}

/// Immutable domain model representing a Center Point user account.
class AccountProfile {
  const AccountProfile({
    required this.id,
    required this.fullName,
    required this.accountNumber,
    required this.balanceKobo,
    required this.accountType,
    required this.verificationStatus,
    this.businessName,
  });

  final String id;
  final String fullName;
  final String accountNumber;
  final int balanceKobo;
  final AccountType accountType;
  final VerificationStatus verificationStatus;
  final String? businessName;

  bool get isPndActive => verificationStatus != VerificationStatus.approved;
}
