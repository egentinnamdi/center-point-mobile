import '../../../../core/result/result.dart';
import '../entities/account_type.dart';
import '../entities/otp_challenge.dart';
import '../entities/otp_verification.dart';
import '../entities/session_status.dart';

/// Pure-Dart domain repository contract for authentication & onboarding (`ONB-01..05`).
abstract interface class OnboardingRepository {
  Future<Result<SessionStatus>> checkSession();

  Future<Result<OtpChallenge>> requestOtp({
    required String dialCode,
    required String phoneNumber,
    required AccountType accountType,
    required bool isSignIn,
  });

  Future<Result<OtpChallenge>> resendOtp({
    required String challengeId,
  });

  Future<Result<OtpVerification>> verifyOtp({
    required String challengeId,
    required String otpCode,
  });

  Future<Result<void>> logout();
}
