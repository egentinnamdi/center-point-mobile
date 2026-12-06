import '../../../../core/result/result.dart';
import '../entities/individual_kyc_submission.dart';
import '../entities/selfie_capture_payload.dart';

/// Pure-Dart domain repository contract for Individual KYC (`IND-01..05`).
abstract interface class IndividualKycRepository {
  Future<Result<void>> savePersonalDetails({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String gender,
    required String address,
    required String email,
    String? referralCode,
  });

  Future<Result<void>> verifyIdentityNumber({
    required IdentityIdType idType,
    required String idNumber,
  });

  Future<Result<int>> submitSelfieVerification({
    SelfieCapturePayload? payload,
  });

  Future<Result<IndividualKycSubmission>> createPinAndProvisionAccount({
    required String pin,
  });
}
