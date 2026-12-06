import 'dart:convert';
import 'package:center_point_mobile/core/error/failures.dart';
import 'package:center_point_mobile/core/network/auth_token_store.dart';
import 'package:center_point_mobile/core/network/cp_api_client.dart';
import 'package:center_point_mobile/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:center_point_mobile/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:center_point_mobile/features/onboarding/domain/entities/account_type.dart';
import 'package:center_point_mobile/features/onboarding/domain/usecases/request_otp_use_case.dart';
import 'package:center_point_mobile/features/onboarding/domain/usecases/verify_otp_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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

  test(
      'HttpOnboardingRemoteDataSource.checkSession silently refreshes expired accessToken via refreshToken',
      () async {
    final tokenStore = InMemoryAuthTokenStore();
    await tokenStore.saveSessionTokens(
      accessToken: 'expired_access_tok',
      refreshToken: 'valid_30d_refresh_tok',
    );

    int sessionCalls = 0;
    int refreshCalls = 0;
    final mockClient = MockClient((req) async {
      if (req.url.path == '/v1/auth/session') {
        sessionCalls++;
        if (req.headers['Authorization'] == 'Bearer expired_access_tok') {
          return http.Response(
            jsonEncode({
              'ok': true,
              'data': {'hasActiveSession': false, 'user': null, 'account': null},
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'hasActiveSession': true,
              'user': {
                'id': 'u_1',
                'accountType': 'individual',
                'firstName': 'Tunde',
                'lastName': 'Balogun',
                'kycStatus': 'verified',
              },
              'account': {
                'accountNumber': '9011223344',
                'pndActive': false,
              },
            },
          }),
          200,
        );
      }

      if (req.url.path == '/v1/auth/token/refresh') {
        refreshCalls++;
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'accessToken': 'fresh_access_tok',
              'refreshToken': 'fresh_refresh_tok',
            },
          }),
          200,
        );
      }

      return http.Response('Not found', 404);
    });

    final apiClient = CpApiClient(
      baseUrl: 'https://center-point-backend.vercel.app',
      httpClient: mockClient,
      tokenStore: tokenStore,
    );
    final ds = HttpOnboardingRemoteDataSource(
      apiClient: apiClient,
      tokenStore: tokenStore,
    );

    final status = await ds.checkSession();
    expect(status.hasActiveSession, isTrue);
    expect(status.pndActive, isFalse);
    expect(refreshCalls, 1);
    expect(sessionCalls, 2);
    expect(await tokenStore.getAccessToken(), 'fresh_access_tok');
    expect(await tokenStore.getRefreshToken(), 'fresh_refresh_tok');
  });
}
