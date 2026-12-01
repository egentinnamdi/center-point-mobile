import 'package:center_point_mobile/core/error/failures.dart';
import 'package:center_point_mobile/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:center_point_mobile/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:center_point_mobile/features/onboarding/domain/entities/account_type.dart';
import 'package:center_point_mobile/features/onboarding/domain/usecases/request_otp_use_case.dart';
import 'package:center_point_mobile/features/onboarding/domain/usecases/verify_otp_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late OnboardingRepositoryImpl repository;
  late RequestOtpUseCase requestOtpUseCase;
  late VerifyOtpUseCase verifyOtpUseCase;

  setUp(() {
    repository = OnboardingRepositoryImpl(
      remoteDataSource: const StubOnboardingRemoteDataSource(
        simulatedLatency: Duration.zero,
      ),
    );
    requestOtpUseCase = RequestOtpUseCase(repository);
    verifyOtpUseCase = VerifyOtpUseCase(repository);
  });

  test('RequestOtpUseCase rejects short phone numbers with ValidationFailure',
      () async {
    final result = await requestOtpUseCase(
      const RequestOtpParams(
        dialCode: '+234',
        phoneNumber: '80345',
        accountType: AccountType.individual,
        isSignIn: false,
        agreedToTerms: true,
      ),
    );

    expect(result.isFailure, isTrue);
    result.fold(
      onSuccess: (_) => fail('Expected ValidationFailure'),
      onFailure: (f) => expect(f, isA<ValidationFailure>()),
    );
  });

  test('RequestOtpUseCase rejects unchecked terms with ValidationFailure',
      () async {
    final result = await requestOtpUseCase(
      const RequestOtpParams(
        dialCode: '+234',
        phoneNumber: '803 456 7890',
        accountType: AccountType.individual,
        isSignIn: false,
        agreedToTerms: false,
      ),
    );

    expect(result.isFailure, isTrue);
  });

  test('VerifyOtpUseCase validates 6-digit format and returns OtpVerification',
      () async {
    final badResult = await verifyOtpUseCase(
      const VerifyOtpParams(challengeId: 'chg_1', otpCode: '123'),
    );
    expect(badResult.isFailure, isTrue);

    final okResult = await verifyOtpUseCase(
      const VerifyOtpParams(challengeId: 'chg_1', otpCode: '482950'),
    );
    expect(okResult.isSuccess, isTrue);
  });
}
