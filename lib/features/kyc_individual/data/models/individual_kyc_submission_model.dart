import '../../domain/entities/individual_kyc_submission.dart';

/// Data-layer DTO for Individual KYC & 9PSB virtual account provisioning.
final class IndividualKycSubmissionModel {
  const IndividualKycSubmissionModel({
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

  IndividualKycSubmission toEntity() => IndividualKycSubmission(
        firstName: firstName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
        email: email,
        referralCode: referralCode,
        idType: idType,
        idNumber: idNumber,
        selfieMatchScore: selfieMatchScore,
        accountNumber: accountNumber,
        bankName: bankName,
        pndActive: pndActive,
      );
}
