import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/individual_kyc_submission.dart';
import '../entities/selfie_capture_payload.dart';
import '../repositories/individual_kyc_repository.dart';

final class CaptureSelfieParams {
  const CaptureSelfieParams({this.payload});

  final SelfieCapturePayload? payload;
}

/// Captures and verifies liveness + face match (`IND-03`).
final class CaptureSelfieMatchUseCase
    implements UseCase<int, CaptureSelfieParams> {
  const CaptureSelfieMatchUseCase(this.repository);

  final IndividualKycRepository repository;

  @override
  Future<Result<int>> call(CaptureSelfieParams params) {
    return repository.submitSelfieVerification(payload: params.payload);
  }
}

final class CreateTransactionPinParams {
  const CreateTransactionPinParams({required this.pin});
  final String pin;
}

/// Validates 4-digit PIN and provisions the PND-restricted 9PSB account (`IND-04 -> IND-05`).
final class CreateTransactionPinUseCase
    implements UseCase<IndividualKycSubmission, CreateTransactionPinParams> {
  const CreateTransactionPinUseCase(this.repository);

  final IndividualKycRepository repository;

  @override
  Future<Result<IndividualKycSubmission>> call(
    CreateTransactionPinParams params,
  ) async {
    if (!RegExp(r'^\d{4}$').hasMatch(params.pin)) {
      return const Err(ValidationFailure('Enter a 4-digit transaction PIN.'));
    }
    return repository.createPinAndProvisionAccount(pin: params.pin);
  }
}
