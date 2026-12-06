import '../../domain/entities/otp_challenge.dart';

/// Data-layer DTO for `POST /v1/auth/otp/request` and `/resend`.
final class OtpChallengeModel {
  const OtpChallengeModel({
    required this.challengeId,
    required this.maskedDestination,
    required this.resendCooldownSeconds,
    this.devOtp,
  });

  factory OtpChallengeModel.fromJson(Map<String, dynamic> json) {
    final challengeId =
        (json['challengeId'] ?? json['challenge_id'] ?? '') as String;
    final maskedDestination =
        (json['maskedDestination'] ?? json['masked_destination'] ?? '')
            as String;
    final cooldownRaw =
        json['resendCooldownSeconds'] ?? json['resend_cooldown_seconds'];
    final devOtp = (json['devOtp'] ?? json['dev_otp']) as String?;
    return OtpChallengeModel(
      challengeId: challengeId,
      maskedDestination: maskedDestination,
      resendCooldownSeconds: cooldownRaw is int ? cooldownRaw : 45,
      devOtp: devOtp,
    );
  }

  final String challengeId;
  final String maskedDestination;
  final int resendCooldownSeconds;
  final String? devOtp;

  Map<String, dynamic> toJson() => {
        'challengeId': challengeId,
        'maskedDestination': maskedDestination,
        'resendCooldownSeconds': resendCooldownSeconds,
        if (devOtp != null) 'devOtp': devOtp,
      };

  OtpChallenge toEntity() => OtpChallenge(
        challengeId: challengeId,
        maskedDestination: maskedDestination,
        resendCooldownSeconds: resendCooldownSeconds,
        devOtp: devOtp,
      );
}
