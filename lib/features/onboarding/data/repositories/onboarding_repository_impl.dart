import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/account_type.dart';
import '../../domain/entities/otp_challenge.dart';
import '../../domain/entities/otp_verification.dart';
import '../../domain/entities/session_status.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_remote_data_source.dart';

/// Concrete [OnboardingRepository] mapping Data DTOs to Domain Entities and
/// translating [AppException]s into typed [Failure]s.
final class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({required this.remoteDataSource});

  final OnboardingRemoteDataSource remoteDataSource;

  Failure _mapException(AppException e) {
    return switch (e) {
      NetworkException() => NetworkFailure(e.message),
      ValidationException() => ValidationFailure(e.message),
      UnauthorizedException() =>
        ServerFailure(e.message, statusCode: e.statusCode ?? 401),
      ServerException() => ServerFailure(e.message, statusCode: e.statusCode),
      CacheException() => CacheFailure(e.message),
    };
  }

  @override
  Future<Result<SessionStatus>> checkSession() async {
    try {
      final dto = await remoteDataSource.checkSession();
      return Success(dto.toEntity());
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(ServerFailure('Unable to check session status.'));
    }
  }

  @override
  Future<Result<OtpChallenge>> requestOtp({
    required String dialCode,
    required String phoneNumber,
    required AccountType accountType,
    required bool isSignIn,
  }) async {
    try {
      final dto = await remoteDataSource.requestOtp(
        dialCode: dialCode,
        phoneNumber: phoneNumber,
        accountType: accountType,
        isSignIn: isSignIn,
      );
      return Success(dto.toEntity());
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(
        ServerFailure('Could not send verification code. Try again.'),
      );
    }
  }

  @override
  Future<Result<OtpChallenge>> resendOtp({
    required String challengeId,
  }) async {
    try {
      final dto = await remoteDataSource.resendOtp(challengeId: challengeId);
      return Success(dto.toEntity());
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(ServerFailure('Could not resend verification code.'));
    }
  }

  @override
  Future<Result<OtpVerification>> verifyOtp({
    required String challengeId,
    required String otpCode,
  }) async {
    try {
      final dto = await remoteDataSource.verifyOtp(
        challengeId: challengeId,
        otpCode: otpCode,
      );
      return Success(dto.toEntity());
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(
        ServerFailure('Verification failed. Please try again.'),
      );
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await remoteDataSource.logout();
      return const Success(null);
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(ServerFailure('Could not sign out right now.'));
    }
  }
}
