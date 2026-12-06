import '../../domain/entities/otp_verification.dart';

/// Data-layer DTO for `POST /v1/auth/otp/verify`.
final class OtpVerificationModel {
  const OtpVerificationModel({
    required this.verified,
    required this.onboardingToken,
    required this.isExistingAccount,
    this.nextStep,
    this.accessToken,
    this.refreshToken,
    this.pndActive = false,
    this.kycStatus,
    this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.email,
  });

  factory OtpVerificationModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : null;
    final account = json['account'] is Map<String, dynamic>
        ? json['account'] as Map<String, dynamic>
        : null;

    final isExisting =
        (json['isExistingAccount'] ?? json['is_existing_account']) as bool? ??
            false;
    final kycStatus = user?['kycStatus'] as String?;
    final pndActive = account != null
        ? (account['pndActive'] as bool? ?? true)
        : (isExisting && kycStatus != 'verified');

    return OtpVerificationModel(
      verified: json['verified'] as bool? ?? false,
      onboardingToken:
          (json['onboardingToken'] ?? json['onboarding_token'] ?? '') as String,
      isExistingAccount: isExisting,
      nextStep:
          (json['nextStep'] ?? user?['onboardingStep']) as String?,
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      pndActive: pndActive,
      kycStatus: kycStatus,
      firstName: user?['firstName'] as String?,
      lastName: user?['lastName'] as String?,
      dateOfBirth: user?['dateOfBirth'] as String?,
      email: user?['email'] as String?,
    );
  }

  final bool verified;
  final String onboardingToken;
  final bool isExistingAccount;
  final String? nextStep;
  final String? accessToken;
  final String? refreshToken;
  final bool pndActive;
  final String? kycStatus;
  final String? firstName;
  final String? lastName;
  final String? dateOfBirth;
  final String? email;

  Map<String, dynamic> toJson() => {
        'verified': verified,
        'onboardingToken': onboardingToken,
        'isExistingAccount': isExistingAccount,
        if (nextStep != null) 'nextStep': nextStep,
        'pndActive': pndActive,
        if (kycStatus != null) 'kycStatus': kycStatus,
      };

  OtpVerification toEntity() => OtpVerification(
        verified: verified,
        onboardingToken: onboardingToken,
        isExistingAccount: isExistingAccount,
        nextStep: nextStep,
        pndActive: pndActive,
        kycStatus: kycStatus,
        firstName: firstName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
        email: email,
      );
}
