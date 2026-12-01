import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/account_type.dart';
import '../models/otp_challenge_model.dart';
import '../models/otp_verification_model.dart';
import '../models/session_status_model.dart';

/// Remote data source boundary for onboarding endpoints ([ApiEndpoints]).
///
/// Replace [StubOnboardingRemoteDataSource] in `ServiceLocator` with an HTTP
/// implementation once backend endpoints are live.
abstract interface class OnboardingRemoteDataSource {
  Future<SessionStatusModel> checkSession();

  Future<OtpChallengeModel> requestOtp({
    required String dialCode,
    required String phoneNumber,
    required AccountType accountType,
    required bool isSignIn,
  });

  Future<OtpChallengeModel> resendOtp({
    required String challengeId,
  });

  Future<OtpVerificationModel> verifyOtp({
    required String challengeId,
    required String otpCode,
  });
}

/// Frontend-only stub implementation of [OnboardingRemoteDataSource].
final class StubOnboardingRemoteDataSource
    implements OnboardingRemoteDataSource {
  const StubOnboardingRemoteDataSource({
    this.simulatedLatency = const Duration(milliseconds: 250),
  });

  final Duration simulatedLatency;

  @override
  Future<SessionStatusModel> checkSession() async {
    // TODO(backend-api): GET ${ApiEndpoints.checkSession}
    final _ = ApiEndpoints.checkSession;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return const SessionStatusModel(hasActiveSession: false);
  }

  @override
  Future<OtpChallengeModel> requestOtp({
    required String dialCode,
    required String phoneNumber,
    required AccountType accountType,
    required bool isSignIn,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.requestOtp}
    final _ = ApiEndpoints.requestOtp;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return OtpChallengeModel(
      challengeId: 'chg_stub_${DateTime.now().millisecondsSinceEpoch}',
      maskedDestination: '$dialCode $phoneNumber',
      resendCooldownSeconds: 45,
    );
  }

  @override
  Future<OtpChallengeModel> resendOtp({
    required String challengeId,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.resendOtp}
    final _ = ApiEndpoints.resendOtp;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return OtpChallengeModel(
      challengeId: challengeId,
      maskedDestination: '+234',
      resendCooldownSeconds: 45,
    );
  }

  @override
  Future<OtpVerificationModel> verifyOtp({
    required String challengeId,
    required String otpCode,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.verifyOtp}
    final _ = ApiEndpoints.verifyOtp;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return const OtpVerificationModel(
      verified: true,
      onboardingToken: 'onb_tok_stub_placeholder',
      isExistingAccount: false,
    );
  }
}
