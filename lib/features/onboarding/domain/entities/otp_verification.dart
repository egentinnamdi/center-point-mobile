/// Pure-Dart domain entity returned when a 6-digit OTP is verified (`ONB-05`).
final class OtpVerification {
  const OtpVerification({
    required this.verified,
    required this.onboardingToken,
    required this.isExistingAccount,
  });

  final bool verified;
  final String onboardingToken;
  final bool isExistingAccount;
}
