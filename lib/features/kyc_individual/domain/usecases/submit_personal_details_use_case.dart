import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../repositories/individual_kyc_repository.dart';

final class SubmitPersonalDetailsParams {
  const SubmitPersonalDetailsParams({
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.email,
    this.referralCode,
  });

  final String firstName;
  final String lastName;
  final String dateOfBirth;
  final String email;
  final String? referralCode;
}

/// Validates and submits `IND-01` personal details.
final class SubmitPersonalDetailsUseCase
    implements UseCase<void, SubmitPersonalDetailsParams> {
  const SubmitPersonalDetailsUseCase(this.repository);

  final IndividualKycRepository repository;

  @override
  Future<Result<void>> call(SubmitPersonalDetailsParams params) async {
    if (params.firstName.trim().isEmpty || params.lastName.trim().isEmpty) {
      return const Err(
        ValidationFailure('Enter your first and last name as on your BVN/NIN.'),
      );
    }
    if (params.dateOfBirth.trim().isEmpty) {
      return const Err(ValidationFailure('Enter your date of birth.'));
    }
    if (!params.email.contains('@')) {
      return const Err(ValidationFailure('Enter a valid email address.'));
    }

    return repository.savePersonalDetails(
      firstName: params.firstName.trim(),
      lastName: params.lastName.trim(),
      dateOfBirth: params.dateOfBirth.trim(),
      email: params.email.trim(),
      referralCode: params.referralCode?.trim(),
    );
  }
}
