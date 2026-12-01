import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/otp_challenge.dart';
import '../repositories/onboarding_repository.dart';

final class ResendOtpParams {
  const ResendOtpParams({required this.challengeId});
  final String challengeId;
}

/// Resends the 6-digit SMS OTP for the active challenge (`ONB-05`).
final class ResendOtpUseCase implements UseCase<OtpChallenge, ResendOtpParams> {
  const ResendOtpUseCase(this.repository);

  final OnboardingRepository repository;

  @override
  Future<Result<OtpChallenge>> call(ResendOtpParams params) {
    return repository.resendOtp(challengeId: params.challengeId);
  }
}
