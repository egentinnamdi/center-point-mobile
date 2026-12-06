/// Pure-Dart domain entity representing an active SMS OTP challenge (`ONB-04` / `ONB-05`).
final class OtpChallenge {
  const OtpChallenge({
    required this.challengeId,
    required this.maskedDestination,
    required this.resendCooldownSeconds,
    this.devOtp,
  });

  final String challengeId;
  final String maskedDestination;
  final int resendCooldownSeconds;
  final String? devOtp;
}
