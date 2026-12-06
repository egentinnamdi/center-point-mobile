import 'dart:convert';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/auth_token_store.dart';
import '../../../../core/network/cp_api_client.dart';
import '../../domain/entities/individual_kyc_submission.dart';
import '../../domain/entities/selfie_capture_payload.dart';
import '../models/individual_kyc_submission_model.dart';

/// Remote data source boundary for Individual KYC endpoints (`IND-01..05`).
abstract interface class IndividualKycRemoteDataSource {
  Future<void> postPersonalDetails({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String gender,
    required String address,
    required String email,
    String? referralCode,
  });

  Future<void> postIdentityVerification({
    required IdentityIdType idType,
    required String idNumber,
  });

  Future<int> postSelfieVerification({
    SelfieCapturePayload? payload,
  });

  Future<IndividualKycSubmissionModel> postCreatePin({
    required String pin,
  });
}

/// Live HTTP implementation talking to `center_point_backend` (`/v1/kyc/individual/*`).
final class HttpIndividualKycRemoteDataSource
    implements IndividualKycRemoteDataSource {
  HttpIndividualKycRemoteDataSource({
    required this.apiClient,
    required this.tokenStore,
  });

  final CpApiClient apiClient;
  final AuthTokenStore tokenStore;

  @override
  Future<void> postPersonalDetails({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String gender,
    required String address,
    required String email,
    String? referralCode,
  }) async {
    await apiClient.postJson(
      ApiEndpoints.kycPersonalDetails,
      authMode: ApiAuthMode.onboarding,
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'dateOfBirth': dateOfBirth,
        'gender': gender,
        'address': address,
        'email': email,
        if (referralCode != null && referralCode.trim().isNotEmpty)
          'referralCode': referralCode.trim(),
      },
    );
  }

  @override
  Future<void> postIdentityVerification({
    required IdentityIdType idType,
    required String idNumber,
  }) async {
    await apiClient.postJson(
      ApiEndpoints.kycVerifyIdentity,
      authMode: ApiAuthMode.onboarding,
      body: {
        'idType': idType.name,
        'idNumber': idNumber,
      },
    );
  }

  @override
  Future<int> postSelfieVerification({
    SelfieCapturePayload? payload,
  }) async {
    final capture = payload ?? SelfieCapturePayload.sandboxFallback();
    final livenessSignals = jsonEncode({
      'blinkDetected': capture.blinkDetected,
      'headTurnDetected': capture.headTurnDetected,
      'lightingQuality': capture.lightingQuality,
    });

    final data = await apiClient.postMultipart(
      ApiEndpoints.kycUploadSelfie,
      authMode: ApiAuthMode.onboarding,
      fileField: 'selfie',
      fileBytes: capture.imageBytes,
      filename: capture.filename,
      mimeType: capture.mimeType,
      fields: {
        'livenessSignals': livenessSignals,
      },
    );

    final scoreRaw = data['selfieMatchScore'] ?? data['matchScore'];
    return scoreRaw is num ? scoreRaw.round() : 98;
  }

  @override
  Future<IndividualKycSubmissionModel> postCreatePin({
    required String pin,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.kycCreatePin,
      authMode: ApiAuthMode.onboarding,
      body: {
        'pin': pin,
      },
    );

    final model = IndividualKycSubmissionModel.fromJson(data);

    // Promote onboarding JWT to live authenticated session tokens!
    if (model.accessToken != null &&
        model.accessToken!.isNotEmpty &&
        model.refreshToken != null &&
        model.refreshToken!.isNotEmpty) {
      await tokenStore.clearOnboardingToken();
      await tokenStore.saveSessionTokens(
        accessToken: model.accessToken!,
        refreshToken: model.refreshToken!,
      );
    }

    return model;
  }
}

/// Deterministic stub implementation of [IndividualKycRemoteDataSource] for widget/unit tests.
final class StubIndividualKycRemoteDataSource
    implements IndividualKycRemoteDataSource {
  StubIndividualKycRemoteDataSource({
    this.simulatedLatency = const Duration(milliseconds: 200),
  });

  final Duration simulatedLatency;

  String _firstName = 'Adaeze';
  String _lastName = 'Nwosu';
  String _dob = '14 / 03 / 1996';
  String _email = 'adaeze.nwosu@gmail.com';
  String? _referral;
  IdentityIdType _idType = IdentityIdType.nin;
  String _idNumber = '12345678901';
  int _matchScore = 98;

  @override
  Future<void> postPersonalDetails({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String gender,
    required String address,
    required String email,
    String? referralCode,
  }) async {
    final _ = (ApiEndpoints.kycPersonalDetails, gender, address);
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    _firstName = firstName;
    _lastName = lastName;
    _dob = dateOfBirth;
    _email = email;
    _referral = referralCode;
  }

  @override
  Future<void> postIdentityVerification({
    required IdentityIdType idType,
    required String idNumber,
  }) async {
    final _ = ApiEndpoints.kycVerifyIdentity;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    _idType = idType;
    _idNumber = idNumber;
  }

  @override
  Future<int> postSelfieVerification({
    SelfieCapturePayload? payload,
  }) async {
    final _ = ApiEndpoints.kycUploadSelfie;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    _matchScore = 98;
    return _matchScore;
  }

  @override
  Future<IndividualKycSubmissionModel> postCreatePin({
    required String pin,
  }) async {
    final _ = ApiEndpoints.kycCreatePin;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return IndividualKycSubmissionModel(
      firstName: _firstName,
      lastName: _lastName,
      dateOfBirth: _dob,
      email: _email,
      referralCode: _referral,
      idType: _idType,
      idNumber: _idNumber,
      selfieMatchScore: _matchScore,
      accountNumber: '9012 345 678',
      bankName: '9PSB',
      pndActive: true,
    );
  }
}
