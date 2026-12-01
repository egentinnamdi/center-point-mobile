import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/otp_verification.dart';
import '../repositories/onboarding_repository.dart';

final class VerifyOtpParams {
  const VerifyOtpParams({
    required this.challengeId,
    required this.otpCode,
  });

  final String challengeId;
  final String otpCode;
}

/// Validates and verifies the 6-digit SMS OTP (`ONB-05`).
final class VerifyOtpUseCase
    implements UseCase<OtpVerification, VerifyOtpParams> {
  const VerifyOtpUseCase(this.repository);

  final OnboardingRepository repository;

  @override
  Future<Result<OtpVerification>> call(VerifyOtpParams params) async {
    final cleanCode = params.otpCode.trim();
    if (cleanCode.length != 6 || !RegExp(r'^\d{6}$').hasMatch(cleanCode)) {
      return const Err(
        ValidationFailure('Enter the 6-digit verification code sent by SMS.'),
      );
    }

    return repository.verifyOtp(
      challengeId: params.challengeId,
      otpCode: cleanCode,
    );
  }
}
