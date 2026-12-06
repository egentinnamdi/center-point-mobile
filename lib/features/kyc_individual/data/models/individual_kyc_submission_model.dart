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
    this.accessToken,
    this.refreshToken,
  });

  factory IndividualKycSubmissionModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : null;
    final account = json['account'] is Map<String, dynamic>
        ? json['account'] as Map<String, dynamic>
        : null;

    final rawIdType = (json['idType'] as String? ?? 'nin').toLowerCase();
    final idType =
        rawIdType == 'bvn' ? IdentityIdType.bvn : IdentityIdType.nin;
    final scoreRaw = json['selfieMatchScore'] ?? json['matchScore'];
    final score = scoreRaw is num ? scoreRaw.round() : 98;

    return IndividualKycSubmissionModel(
      firstName:
          (json['firstName'] ?? user?['firstName'] ?? '') as String,
      lastName: (json['lastName'] ?? user?['lastName'] ?? '') as String,
      dateOfBirth:
          (json['dateOfBirth'] ?? user?['dateOfBirth'] ?? '') as String,
      email: (json['email'] ?? user?['email'] ?? '') as String,
      referralCode:
          (json['referralCode'] ?? user?['referralCode']) as String?,
      idType: idType,
      idNumber: (json['idNumberMasked'] ?? json['idNumber'] ?? '') as String,
      selfieMatchScore: score,
      accountNumber: (json['accountNumber'] ??
          account?['formattedAccountNumber'] ??
          account?['accountNumber'] ??
          '') as String,
      bankName: (json['bankName'] ?? account?['bankName'] ?? '9PSB') as String,
      pndActive: (json['pndActive'] ?? account?['pndActive'] ?? true) as bool,
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
    );
  }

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
  final String? accessToken;
  final String? refreshToken;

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
