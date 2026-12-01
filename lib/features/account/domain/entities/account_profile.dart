import '../../../onboarding/domain/entities/account_type.dart';
import 'verification_status.dart';

/// Pure-Dart domain entity representing a Center Point 9PSB account.
final class AccountProfile {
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
