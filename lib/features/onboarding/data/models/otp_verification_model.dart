import '../../domain/entities/otp_verification.dart';

/// Data-layer DTO for `POST /v1/auth/otp/verify`.
final class OtpVerificationModel {
  const OtpVerificationModel({
    required this.verified,
    required this.onboardingToken,
    required this.isExistingAccount,
  });

  factory OtpVerificationModel.fromJson(Map<String, dynamic> json) {
    return OtpVerificationModel(
      verified: json['verified'] as bool? ?? false,
      onboardingToken: json['onboarding_token'] as String? ?? '',
      isExistingAccount: json['is_existing_account'] as bool? ?? false,
    );
  }

  final bool verified;
  final String onboardingToken;
  final bool isExistingAccount;

  Map<String, dynamic> toJson() => {
        'verified': verified,
        'onboarding_token': onboardingToken,
        'is_existing_account': isExistingAccount,
      };

  OtpVerification toEntity() => OtpVerification(
        verified: verified,
        onboardingToken: onboardingToken,
        isExistingAccount: isExistingAccount,
      );
}
