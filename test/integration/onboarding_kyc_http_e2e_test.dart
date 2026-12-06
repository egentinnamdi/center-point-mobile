import 'dart:convert';
import 'package:center_point_mobile/app.dart';
import 'package:center_point_mobile/core/network/auth_token_store.dart';
import 'package:center_point_mobile/core/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Full-stack UI + HTTP wire-protocol tests verifying that every single screen
/// from Phone Number (`ONB-04`) -> OTP (`ONB-05`) -> Personal Details (`IND-01`)
/// -> BVN/NIN (`IND-02`) -> Face Verification multipart JPEG (`IND-03`)
/// -> Transaction PIN (`IND-04`) -> 9PSB Account Number (`IND-05`) -> Live PND Home (`PND-01`)
/// speaks the exact `center_point_backend` REST + Bearer JWT contract.
void main() {
  testWidgets(
      'Live HTTP E2E Sign-Up flow: ONB-02..05 -> IND-01..05 -> PND-01 with real multipart selfie & 9PSB NUBAN',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final calledEndpoints = <String>[];
    String? receivedSelfieContentType;
    bool receivedSelfieJpegMagic = false;
    bool receivedLivenessSignals = false;
    final tokenStore = InMemoryAuthTokenStore();

    final mockClient = MockClient((http.Request request) async {
      final routeKey = '${request.method} ${request.url.path}';
      calledEndpoints.add(routeKey);

      if (routeKey == 'POST /v1/auth/otp/request') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['dialCode'], '+234');
        expect(body['accountType'], 'individual');
        expect(body['isSignIn'], isFalse);

        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'challengeId': 'chg_live_1001',
              'maskedDestination': '+234 809 ••• 4321',
              'resendCooldownSeconds': 45,
              'expiresInSeconds': 300,
              'devOtp': '739104',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (routeKey == 'POST /v1/auth/otp/verify') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['challengeId'], 'chg_live_1001');
        expect(body['otpCode'], '739104');

        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'verified': true,
              'isExistingAccount': false,
              'onboardingToken': 'jwt_onb_live_abc',
              'nextStep': 'personal_details',
              'user': {
                'id': 'usr_01',
                'phoneE164': '+2348091234321',
                'accountType': 'individual',
                'onboardingStep': 'personal_details',
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (routeKey == 'POST /v1/kyc/individual/details') {
        expect(request.headers['Authorization'], 'Bearer jwt_onb_live_abc');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['firstName'], 'Chidinma');
        expect(body['lastName'], 'Okeke');
        expect(body['dateOfBirth'], '18 / 06 / 1995');
        expect(body['gender'], 'female');
        expect(body['address'], '14 Admiralty Way, Lekki, Lagos');
        expect(body['email'], 'chidinma.okeke@example.com');

        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'nextStep': 'identity_verification',
              'user': {
                'firstName': 'Chidinma',
                'lastName': 'Okeke',
                'dateOfBirth': '1995-06-18',
                'email': 'chidinma.okeke@example.com',
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (routeKey == 'POST /v1/kyc/individual/identity') {
        expect(request.headers['Authorization'], 'Bearer jwt_onb_live_abc');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['idType'], 'bvn');
        expect(body['idNumber'], '22345678901');

        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'idType': 'bvn',
              'idNumberMasked': '223••••8901',
              'idVerified': true,
              'matchedName': 'Chidinma Okeke',
              'provider': 'sandbox_nibss',
              'nextStep': 'face_verification',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (routeKey == 'POST /v1/kyc/individual/selfie') {
        expect(request.headers['Authorization'], 'Bearer jwt_onb_live_abc');
        receivedSelfieContentType = request.headers['content-type'];
        final rawBytes = request.bodyBytes;
        // Verify multipart body contains JPEG SOI magic bytes (FF D8 FF) and livenessSignals field.
        for (int i = 0; i < rawBytes.length - 2; i++) {
          if (rawBytes[i] == 0xFF &&
              rawBytes[i + 1] == 0xD8 &&
              rawBytes[i + 2] == 0xFF) {
            receivedSelfieJpegMagic = true;
            break;
          }
        }
        final latinBody = latin1.decode(rawBytes);
        receivedLivenessSignals = latinBody.contains('livenessSignals') &&
            latinBody.contains('blinkDetected');

        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'attemptId': 'face_att_99',
              'verified': true,
              'selfieMatchScore': 97,
              'matchScore': 97.4,
              'livenessScore': 0.98,
              'provider': 'sandbox_biometrics',
              'nextStep': 'create_pin',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (routeKey == 'POST /v1/kyc/individual/pin') {
        expect(request.headers['Authorization'], 'Bearer jwt_onb_live_abc');
        final body = jsonDecode(request.body) as Map<String, dynamic>;

        // Verify backend weak-PIN error surfaces cleanly in UI
        if (body['pin'] == '0000') {
          return http.Response(
            jsonEncode({
              'ok': false,
              'error': {
                'code': 'WEAK_PIN',
                'message':
                    'Choose a stronger 4-digit PIN (avoid repeating the same digit like 0000).',
              },
            }),
            400,
            headers: {'content-type': 'application/json'},
          );
        }

        expect(body['pin'], '4729');
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'firstName': 'Chidinma',
              'lastName': 'Okeke',
              'dateOfBirth': '1995-06-18',
              'email': 'chidinma.okeke@example.com',
              'idType': 'bvn',
              'idNumberMasked': '223••••8901',
              'selfieMatchScore': 97,
              'accountNumber': '9042 819 305',
              'rawAccountNumber': '9042819305',
              'bankName': '9PSB',
              'pndActive': true,
              'accessToken': 'jwt_access_live_xyz',
              'refreshToken': 'jwt_refresh_live_xyz',
            },
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      }

      if (routeKey == 'GET /v1/kyc/individual/status') {
        expect(request.headers['Authorization'], 'Bearer jwt_access_live_xyz');
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'user': {
                'firstName': 'Chidinma',
                'lastName': 'Okeke',
                'kycStatus': 'pending_review',
              },
              'kyc': {
                'idType': 'bvn',
                'idVerified': true,
                'faceVerified': true,
                'faceMatchScore': 97,
                'reviewStatus': 'in_review',
              },
              'account': {
                'accountNumber': '9042819305',
                'formattedAccountNumber': '9042 819 305',
                'accountName': 'Chidinma Okeke',
                'bankName': '9PSB',
                'availableBalanceKobo': 0,
                'pndActive': true,
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      return http.Response(
        jsonEncode({
          'ok': false,
          'error': {'code': 'NOT_FOUND', 'message': 'Unhandled route $routeKey'},
        }),
        404,
      );
    });

    await tester.pumpWidget(
      CenterPointApp(
        useLiveBackend: true,
        apiBaseUrl: 'http://localhost:4000',
        httpClient: mockClient,
        tokenStore: tokenStore,
        useDeviceCamera: false,
        initialLocation: AppRoutes.welcome,
      ),
    );
    await tester.pumpAndSettle();

    // ONB-02 Welcome -> ONB-03 Account Type -> ONB-04 Phone Number
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Enter phone number and accept terms (live mode starts clean!)
    await tester.enterText(
      find.byKey(const Key('phone_number_input')),
      '8091234321',
    );
    await tester.tap(find.byKey(const Key('terms_checkbox')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    // ONB-05 Verify OTP — verify sandbox devOtp pill renders and tap to autofill
    expect(find.byKey(const Key('sandbox_dev_otp_pill')), findsOneWidget);
    await tester.tap(find.byKey(const Key('sandbox_dev_otp_pill')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    // Confirm onboarding JWT was persisted in AuthTokenStore
    expect(await tokenStore.getOnboardingToken(), 'jwt_onb_live_abc');

    // IND-01 Personal Details
    expect(find.text('Tell us about you'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('ind_first_name')), 'Chidinma');
    await tester.enterText(find.byKey(const Key('ind_last_name')), 'Okeke');
    await tester.enterText(
      find.byKey(const Key('ind_dob')),
      '18 / 06 / 1995',
    );
    await tester.tap(find.byKey(const Key('ind_gender_female')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('ind_address')),
      '14 Admiralty Way, Lekki, Lagos',
    );
    await tester.enterText(
      find.byKey(const Key('ind_email')),
      'chidinma.okeke@example.com',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // IND-02 BVN / NIN Verification (switch to BVN and submit)
    expect(find.text('Verify your identity'), findsOneWidget);
    await tester.tap(find.byKey(const Key('id_toggle_bvn')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('ind_id_number')),
      '22345678901',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // IND-03 Face Verification (multipart JPEG upload)
    expect(find.text('Take a selfie'), findsOneWidget);
    await tester.tap(find.text('Take selfie'));
    await tester.pumpAndSettle();

    expect(receivedSelfieContentType, contains('multipart/form-data'));
    expect(receivedSelfieJpegMagic, isTrue);
    expect(receivedLivenessSignals, isTrue);

    // IND-04 Create Transaction PIN — first test backend weak PIN error handling
    expect(find.text('Create your transaction PIN'), findsOneWidget);
    for (int i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('keypad_digit_0')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Choose a stronger 4-digit PIN (avoid repeating the same digit like 0000).',
      ),
      findsOneWidget,
    );

    // Now enter strong PIN `4729` -> 9PSB account provisioned!
    for (final d in ['4', '7', '2', '9']) {
      await tester.tap(find.byKey(Key('keypad_digit_$d')));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    // Onboarding token cleared, live session tokens saved!
    expect(await tokenStore.getOnboardingToken(), isNull);
    expect(await tokenStore.getAccessToken(), 'jwt_access_live_xyz');
    expect(await tokenStore.getRefreshToken(), 'jwt_refresh_live_xyz');

    // IND-05 Account Created (PND) renders real backend-generated 9PSB NUBAN & user name!
    expect(find.text('You’re in, Chidinma! 🎉'), findsOneWidget);
    expect(find.text('9042 819 305'), findsOneWidget);
    expect(find.text('Chidinma Okeke · 9PSB'), findsOneWidget);

    // Go to home -> PND-01 auto-fetches GET /v1/kyc/individual/status
    await tester.tap(find.text('Go to home'));
    await tester.pumpAndSettle();

    expect(find.text('Chidinma Okeke'), findsOneWidget);
    expect(find.text('CO'), findsOneWidget);
    expect(find.text('9042 819 305 · 9PSB'), findsOneWidget);
    expect(find.text('₦0.00'), findsOneWidget);

    expect(
      calledEndpoints,
      containsAllInOrder([
        'POST /v1/auth/otp/request',
        'POST /v1/auth/otp/verify',
        'POST /v1/kyc/individual/details',
        'POST /v1/kyc/individual/identity',
        'POST /v1/kyc/individual/selfie',
        'POST /v1/kyc/individual/pin',
        'POST /v1/kyc/individual/pin',
        'GET /v1/kyc/individual/status',
      ]),
    );
  });

  testWidgets(
      'Live HTTP E2E Sign-In flow: Existing PND user signs in via OTP and lands on PND-01',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final tokenStore = InMemoryAuthTokenStore();
    final mockClient = MockClient((http.Request request) async {
      final routeKey = '${request.method} ${request.url.path}';

      if (routeKey == 'POST /v1/auth/otp/request') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['isSignIn'], isTrue);
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'challengeId': 'chg_signin_200',
              'maskedDestination': '+234 809 ••• 4321',
              'resendCooldownSeconds': 45,
              'devOtp': '615243',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (routeKey == 'POST /v1/auth/otp/verify') {
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'verified': true,
              'isExistingAccount': true,
              'onboardingToken': '',
              'accessToken': 'jwt_signin_access',
              'refreshToken': 'jwt_signin_refresh',
              'user': {
                'firstName': 'Chidinma',
                'lastName': 'Okeke',
                'kycStatus': 'pending_review',
              },
              'account': {
                'formattedAccountNumber': '9042 819 305',
                'bankName': '9PSB',
                'pndActive': true,
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (routeKey == 'GET /v1/kyc/individual/status') {
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'user': {
                'firstName': 'Chidinma',
                'lastName': 'Okeke',
                'kycStatus': 'pending_review',
              },
              'kyc': {
                'idType': 'bvn',
                'idVerified': true,
                'faceVerified': true,
                'faceMatchScore': 97,
                'reviewStatus': 'in_review',
              },
              'account': {
                'formattedAccountNumber': '9042 819 305',
                'accountName': 'Chidinma Okeke',
                'bankName': '9PSB',
                'availableBalanceKobo': 2500000,
                'pndActive': true,
              },
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      return http.Response('{"ok":false}', 404);
    });

    await tester.pumpWidget(
      CenterPointApp(
        useLiveBackend: true,
        apiBaseUrl: 'http://localhost:4000',
        httpClient: mockClient,
        tokenStore: tokenStore,
        useDeviceCamera: false,
        initialLocation: AppRoutes.welcome,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('I already have an account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('phone_number_input')),
      '8091234321',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sandbox_dev_otp_pill')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    expect(await tokenStore.getAccessToken(), 'jwt_signin_access');
    expect(find.text('Chidinma Okeke'), findsOneWidget);
    expect(find.text('9042 819 305 · 9PSB'), findsOneWidget);
    expect(find.text('₦25,000.00'), findsOneWidget);
  });
}
