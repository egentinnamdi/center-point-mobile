import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/auth_token_store.dart';
import '../../../../core/network/cp_api_client.dart';
import '../../domain/entities/account_type.dart';
import '../models/otp_challenge_model.dart';
import '../models/otp_verification_model.dart';
import '../models/session_status_model.dart';

/// Remote data source boundary for onboarding & auth endpoints ([ApiEndpoints]).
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

  Future<void> logout();
}

/// Live HTTP implementation backed by `center_point_backend` + Neon Postgres,
/// with native Firebase Phone Auth SMS support when `OTP_PROVIDER=firebase`.
final class HttpOnboardingRemoteDataSource
    implements OnboardingRemoteDataSource {
  HttpOnboardingRemoteDataSource({
    required this.apiClient,
    required this.tokenStore,
  });

  final CpApiClient apiClient;
  final AuthTokenStore tokenStore;

  // Active Firebase Phone Auth challenge state (in-memory for current OTP attempt)
  String? _fbPhoneE164;
  String? _fbMaskedDestination;
  AccountType _fbAccountType = AccountType.individual;
  bool _fbIsSignIn = false;
  String? _fbVerificationId;
  int? _fbResendToken;
  PhoneAuthCredential? _fbAutoCredential;

  @override
  Future<SessionStatusModel> checkSession() async {
    final accessToken = await tokenStore.getAccessToken();
    final refreshToken = await tokenStore.getRefreshToken();
    if ((accessToken == null || accessToken.isEmpty) &&
        (refreshToken == null || refreshToken.isEmpty)) {
      return const SessionStatusModel(hasActiveSession: false);
    }

    // If only refresh token is stored (or access token is missing), refresh first.
    if (accessToken == null || accessToken.isEmpty) {
      final refreshed = await apiClient.refreshSession();
      if (!refreshed) {
        return const SessionStatusModel(hasActiveSession: false);
      }
    }

    var data = await apiClient.getJson(
      ApiEndpoints.checkSession,
      authMode: ApiAuthMode.optionalSession,
    );
    var status = SessionStatusModel.fromJson(data);

    // `GET /v1/auth/session` returns HTTP 200 `{ hasActiveSession: false }` when the
    // short-lived 15m accessToken has expired. Silently rotate using the 30-day
    // refreshToken before ever deciding the user is signed out!
    if (!status.hasActiveSession &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      final refreshed = await apiClient.refreshSession();
      if (refreshed) {
        data = await apiClient.getJson(
          ApiEndpoints.checkSession,
          authMode: ApiAuthMode.optionalSession,
        );
        status = SessionStatusModel.fromJson(data);
      }
    }

    if (!status.hasActiveSession) {
      final stillHasRefresh = await tokenStore.getRefreshToken();
      if (stillHasRefresh == null || stillHasRefresh.isEmpty) {
        await tokenStore.clearAll();
      }
    }
    return status;
  }

  Future<String> _dispatchFirebaseSms({
    required String phoneE164,
    int? forceResendingToken,
  }) async {
    if (Firebase.apps.isEmpty) {
      try {
        await Firebase.initializeApp();
      } catch (err) {
        throw ServerException(
          'Firebase is not initialized on this device ($err). Rebuild the app after adding google-services.json.',
          code: 'FIREBASE_NOT_INITIALIZED',
        );
      }
    }

    _fbAutoCredential = null;
    final completer = Completer<String>();

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneE164,
      timeout: const Duration(seconds: 60),
      forceResendingToken: forceResendingToken,
      verificationCompleted: (PhoneAuthCredential credential) {
        _fbAutoCredential = credential;
        if (!completer.isCompleted) {
          completer.complete(_fbVerificationId ?? 'auto_verified');
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          final rawMsg = (e.message ?? '').trim();
          final friendly = switch (e.code) {
            'invalid-phone-number' =>
              'Enter a valid Nigerian mobile number (e.g. 0803 123 4567).',
            'too-many-requests' =>
              'Too many SMS attempts on this device. Wait a few minutes and try again.',
            'operation-not-allowed' => rawMsg.toUpperCase().contains('BILLING')
                ? 'Firebase requires the Blaze (pay-as-you-go) plan to send real SMS to Nigerian numbers. Upgrade in Firebase Console or add your number under Phone numbers for testing.'
                : rawMsg.toUpperCase().contains('REGION')
                    ? 'Nigeria (+234) is blocked by Firebase SMS region policy. Allow Nigeria in Authentication -> Settings -> SMS region policy.'
                    : (rawMsg.isNotEmpty
                        ? 'Firebase Phone Auth rejected: $rawMsg'
                        : 'Enable Phone Sign-in & Blaze billing in Firebase Console (center-point-ng-2026).'),
            'missing-client-identifier' || 'app-not-authorized' =>
              'Firebase app verification failed ($rawMsg). Ensure SHA-1/SHA-256 and google-services.json are synced.',
            _ => rawMsg.isNotEmpty
                ? 'Firebase Auth (${e.code}): $rawMsg'
                : 'Could not send SMS verification code via Firebase.',
          };
          completer.completeError(
            ServerException(friendly, code: e.code),
          );
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        _fbVerificationId = verificationId;
        _fbResendToken = resendToken;
        if (!completer.isCompleted) {
          completer.complete(verificationId);
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _fbVerificationId = verificationId;
        if (!completer.isCompleted) {
          completer.complete(verificationId);
        }
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () => throw const NetworkException(
        'SMS verification request timed out. Check your internet connection and try again.',
      ),
    );
  }

  @override
  Future<OtpChallengeModel> requestOtp({
    required String dialCode,
    required String phoneNumber,
    required AccountType accountType,
    required bool isSignIn,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.requestOtp,
      authMode: ApiAuthMode.none,
      body: {
        'dialCode': dialCode,
        'phoneNumber': phoneNumber,
        'accountType': accountType.name,
        'isSignIn': isSignIn,
      },
    );

    if (data['provider'] == 'firebase') {
      final phoneE164 = (data['phoneE164'] as String? ?? '').trim();
      final masked =
          (data['maskedDestination'] as String? ?? phoneE164).trim();
      final cooldown = (data['resendCooldownSeconds'] as num?)?.toInt() ?? 45;

      _fbPhoneE164 = phoneE164;
      _fbMaskedDestination = masked;
      _fbAccountType = accountType;
      _fbIsSignIn = isSignIn;

      final verificationId = await _dispatchFirebaseSms(phoneE164: phoneE164);
      return OtpChallengeModel(
        challengeId: 'fb:$verificationId',
        maskedDestination: masked,
        resendCooldownSeconds: cooldown,
      );
    }

    return OtpChallengeModel.fromJson(data);
  }

  @override
  Future<OtpChallengeModel> resendOtp({
    required String challengeId,
  }) async {
    if (challengeId.startsWith('fb:') && _fbPhoneE164 != null) {
      final verificationId = await _dispatchFirebaseSms(
        phoneE164: _fbPhoneE164!,
        forceResendingToken: _fbResendToken,
      );
      return OtpChallengeModel(
        challengeId: 'fb:$verificationId',
        maskedDestination: _fbMaskedDestination ?? _fbPhoneE164!,
        resendCooldownSeconds: 45,
      );
    }

    final data = await apiClient.postJson(
      ApiEndpoints.resendOtp,
      authMode: ApiAuthMode.none,
      body: {
        'challengeId': challengeId,
      },
    );
    return OtpChallengeModel.fromJson(data);
  }

  @override
  Future<OtpVerificationModel> verifyOtp({
    required String challengeId,
    required String otpCode,
  }) async {
    Map<String, dynamic> data;

    if (challengeId.startsWith('fb:')) {
      final verificationId =
          _fbVerificationId ?? challengeId.substring('fb:'.length);
      final PhoneAuthCredential credential = _fbAutoCredential ??
          PhoneAuthProvider.credential(
            verificationId: verificationId,
            smsCode: otpCode.trim(),
          );

      final UserCredential userCred;
      try {
        userCred = await FirebaseAuth.instance.signInWithCredential(credential);
      } on FirebaseAuthException catch (e) {
        final msg = switch (e.code) {
          'invalid-verification-code' =>
            'Incorrect 6-digit code. Check the SMS and try again.',
          'session-expired' =>
            'Verification code expired. Tap Resend code to get a new SMS.',
          _ => e.message ?? 'Could not verify SMS code. Please try again.',
        };
        throw ServerException(msg, statusCode: 401, code: e.code);
      }

      final idToken = await userCred.user?.getIdToken(true);
      if (idToken == null || idToken.isEmpty) {
        throw const ServerException(
          'Could not obtain Firebase verification token. Please try again.',
          code: 'FIREBASE_ID_TOKEN_MISSING',
        );
      }

      data = await apiClient.postJson(
        ApiEndpoints.verifyFirebasePhone,
        authMode: ApiAuthMode.none,
        body: {
          'idToken': idToken,
          'accountType': _fbAccountType.name,
          'isSignIn': _fbIsSignIn,
        },
      );

      // Clear temporary client-side Firebase auth session now that Center Point JWT is issued.
      _fbAutoCredential = null;
      await FirebaseAuth.instance.signOut().catchError((_) {});
    } else {
      data = await apiClient.postJson(
        ApiEndpoints.verifyOtp,
        authMode: ApiAuthMode.none,
        body: {
          'challengeId': challengeId,
          'otpCode': otpCode,
        },
      );
    }

    final model = OtpVerificationModel.fromJson(data);

    if (model.verified) {
      if (model.isExistingAccount &&
          model.accessToken != null &&
          model.accessToken!.isNotEmpty &&
          model.refreshToken != null &&
          model.refreshToken!.isNotEmpty) {
        await tokenStore.clearOnboardingToken();
        await tokenStore.saveSessionTokens(
          accessToken: model.accessToken!,
          refreshToken: model.refreshToken!,
        );
      } else if (model.onboardingToken.isNotEmpty) {
        await tokenStore.saveOnboardingToken(model.onboardingToken);
      }
    }

    return model;
  }

  @override
  Future<void> logout() async {
    try {
      final accessToken = await tokenStore.getAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        await apiClient.postJson(
          ApiEndpoints.logout,
          authMode: ApiAuthMode.session,
        );
      }
    } catch (_) {
      // Always clear local session even if the server is offline or token expired.
    } finally {
      await tokenStore.clearAll();
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut().catchError((_) {});
      }
    }
  }
}

/// Deterministic stub implementation of [OnboardingRemoteDataSource] for widget/unit tests.
final class StubOnboardingRemoteDataSource
    implements OnboardingRemoteDataSource {
  const StubOnboardingRemoteDataSource({
    this.simulatedLatency = const Duration(milliseconds: 250),
  });

  final Duration simulatedLatency;

  @override
  Future<SessionStatusModel> checkSession() async {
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
    final _ = ApiEndpoints.verifyOtp;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return const OtpVerificationModel(
      verified: true,
      onboardingToken: 'onb_tok_stub_placeholder',
      isExistingAccount: false,
      nextStep: 'personal_details',
    );
  }

  @override
  Future<void> logout() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
  }
}
