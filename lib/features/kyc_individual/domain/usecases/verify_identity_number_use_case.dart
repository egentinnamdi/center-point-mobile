import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/individual_kyc_submission.dart';
import '../repositories/individual_kyc_repository.dart';

final class VerifyIdentityParams {
  const VerifyIdentityParams({
    required this.idType,
    required this.idNumber,
  });

  final IdentityIdType idType;
  final String idNumber;
}

/// Validates 11-digit BVN/NIN and submits `IND-02` identity lookup.
final class VerifyIdentityNumberUseCase
    implements UseCase<void, VerifyIdentityParams> {
  const VerifyIdentityNumberUseCase(this.repository);

  final IndividualKycRepository repository;

  @override
  Future<Result<void>> call(VerifyIdentityParams params) async {
    final digits = params.idNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 11) {
      final label = params.idType == IdentityIdType.nin ? 'NIN' : 'BVN';
      return Err(ValidationFailure('Enter a valid 11-digit $label.'));
    }

    return repository.verifyIdentityNumber(
      idType: params.idType,
      idNumber: digits,
    );
  }
}
