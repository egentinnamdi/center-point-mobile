import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/individual_kyc_submission.dart';
import '../models/individual_kyc_submission_model.dart';

/// Remote data source boundary for Individual KYC endpoints (`IND-01..05`).
abstract interface class IndividualKycRemoteDataSource {
  Future<void> postPersonalDetails({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String email,
    String? referralCode,
  });

  Future<void> postIdentityVerification({
    required IdentityIdType idType,
    required String idNumber,
  });

  Future<int> postSelfieVerification();

  Future<IndividualKycSubmissionModel> postCreatePin({
    required String pin,
  });
}

/// Frontend-only stub implementation of [IndividualKycRemoteDataSource].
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
    required String email,
    String? referralCode,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.kycPersonalDetails}
    final _ = ApiEndpoints.kycPersonalDetails;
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
    // TODO(backend-api): POST ${ApiEndpoints.kycVerifyIdentity}
    final _ = ApiEndpoints.kycVerifyIdentity;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    _idType = idType;
    _idNumber = idNumber;
  }

  @override
  Future<int> postSelfieVerification() async {
    // TODO(backend-api): POST ${ApiEndpoints.kycUploadSelfie}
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
    // TODO(backend-api): POST ${ApiEndpoints.kycCreatePin}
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
