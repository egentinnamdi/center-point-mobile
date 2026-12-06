import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../repositories/individual_kyc_repository.dart';

final class SubmitPersonalDetailsParams {
  const SubmitPersonalDetailsParams({
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    required this.email,
    this.referralCode,
  });

  final String firstName;
  final String lastName;
  final String dateOfBirth;
  final String gender;
  final String address;
  final String email;
  final String? referralCode;
}

/// Validates and submits `IND-01` personal details (including 9PSB-required gender & address).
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
    final normalizedGender = params.gender.trim().toLowerCase();
    if (normalizedGender != 'male' && normalizedGender != 'female') {
      return const Err(ValidationFailure('Select your gender (Male or Female).'));
    }
    final cleanAddress = params.address.trim();
    if (cleanAddress.length < 5) {
      return const Err(
        ValidationFailure('Enter your residential address (at least 5 characters).'),
      );
    }
    if (cleanAddress.length > 100) {
      return const Err(
        ValidationFailure('Residential address must be 100 characters or fewer.'),
      );
    }
    if (!params.email.contains('@')) {
      return const Err(ValidationFailure('Enter a valid email address.'));
    }

    return repository.savePersonalDetails(
      firstName: params.firstName.trim(),
      lastName: params.lastName.trim(),
      dateOfBirth: params.dateOfBirth.trim(),
      gender: normalizedGender,
      address: cleanAddress,
      email: params.email.trim(),
      referralCode: params.referralCode?.trim(),
    );
  }
}
