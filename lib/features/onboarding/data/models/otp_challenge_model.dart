import '../../domain/entities/otp_challenge.dart';

/// Data-layer DTO for `POST /v1/auth/otp/request` and `/resend`.
final class OtpChallengeModel {
  const OtpChallengeModel({
    required this.challengeId,
    required this.maskedDestination,
    required this.resendCooldownSeconds,
  });

  factory OtpChallengeModel.fromJson(Map<String, dynamic> json) {
    return OtpChallengeModel(
      challengeId: json['challenge_id'] as String,
      maskedDestination: json['masked_destination'] as String,
      resendCooldownSeconds: json['resend_cooldown_seconds'] as int? ?? 45,
    );
  }

  final String challengeId;
  final String maskedDestination;
  final int resendCooldownSeconds;

  Map<String, dynamic> toJson() => {
        'challenge_id': challengeId,
        'masked_destination': maskedDestination,
        'resend_cooldown_seconds': resendCooldownSeconds,
      };

  OtpChallenge toEntity() => OtpChallenge(
        challengeId: challengeId,
        maskedDestination: maskedDestination,
        resendCooldownSeconds: resendCooldownSeconds,
      );
}
