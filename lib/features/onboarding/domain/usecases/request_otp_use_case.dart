import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/account_type.dart';
import '../entities/otp_challenge.dart';
import '../repositories/onboarding_repository.dart';

final class RequestOtpParams {
  const RequestOtpParams({
    required this.dialCode,
    required this.phoneNumber,
    required this.accountType,
    required this.isSignIn,
    required this.agreedToTerms,
  });

  final String dialCode;
  final String phoneNumber;
  final AccountType accountType;
  final bool isSignIn;
  final bool agreedToTerms;
}

/// Validates phone + terms rules and requests a 6-digit SMS OTP (`ONB-04`).
final class RequestOtpUseCase implements UseCase<OtpChallenge, RequestOtpParams> {
  const RequestOtpUseCase(this.repository);

  final OnboardingRepository repository;

  @override
  Future<Result<OtpChallenge>> call(RequestOtpParams params) async {
    final digitsOnly = params.phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10) {
      return const Err(
        ValidationFailure('Enter a valid 10-digit Nigerian phone number.'),
      );
    }
    if (!params.agreedToTerms) {
      return const Err(
        ValidationFailure(
          'Accept the Terms of Use and Privacy Policy to continue.',
        ),
      );
    }

    return repository.requestOtp(
      dialCode: params.dialCode,
      phoneNumber: params.phoneNumber.trim(),
      accountType: params.accountType,
      isSignIn: params.isSignIn,
    );
  }
}
