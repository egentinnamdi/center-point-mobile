/// Pure-Dart domain entity returned when a 6-digit OTP is verified (`ONB-05`).
final class OtpVerification {
  const OtpVerification({
    required this.verified,
    required this.onboardingToken,
    required this.isExistingAccount,
    this.nextStep,
    this.pndActive = false,
    this.kycStatus,
    this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.email,
  });

  final bool verified;
  final String onboardingToken;
  final bool isExistingAccount;
  final String? nextStep;
  final bool pndActive;
  final String? kycStatus;
  final String? firstName;
  final String? lastName;
  final String? dateOfBirth;
  final String? email;
}
