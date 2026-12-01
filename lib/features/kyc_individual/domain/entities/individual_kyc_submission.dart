/// Identity verification document type (`IND-02`).
enum IdentityIdType {
  bvn,
  nin,
}

/// Pure-Dart domain entity for Individual KYC submission (`IND-01..05`).
final class IndividualKycSubmission {
  const IndividualKycSubmission({
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.email,
    this.referralCode,
    required this.idType,
    required this.idNumber,
    required this.selfieMatchScore,
    required this.accountNumber,
    required this.bankName,
    required this.pndActive,
  });

  final String firstName;
  final String lastName;
  final String dateOfBirth;
  final String email;
  final String? referralCode;
  final IdentityIdType idType;
  final String idNumber;
  final int selfieMatchScore;
  final String accountNumber;
  final String bankName;
  final bool pndActive;

  String get fullName => '$firstName $lastName'.trim();
}
