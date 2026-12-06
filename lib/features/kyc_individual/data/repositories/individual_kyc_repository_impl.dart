import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/individual_kyc_submission.dart';
import '../../domain/entities/selfie_capture_payload.dart';
import '../../domain/repositories/individual_kyc_repository.dart';
import '../datasources/individual_kyc_remote_data_source.dart';

/// Concrete [IndividualKycRepository] translating Data DTOs & [AppException]s.
final class IndividualKycRepositoryImpl implements IndividualKycRepository {
  IndividualKycRepositoryImpl({required this.remoteDataSource});

  final IndividualKycRemoteDataSource remoteDataSource;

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
  Future<Result<void>> savePersonalDetails({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String gender,
    required String address,
    required String email,
    String? referralCode,
  }) async {
    try {
      await remoteDataSource.postPersonalDetails(
        firstName: firstName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
        gender: gender,
        address: address,
        email: email,
        referralCode: referralCode,
      );
      return const Success(null);
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(ServerFailure('Could not save personal details.'));
    }
  }

  @override
  Future<Result<void>> verifyIdentityNumber({
    required IdentityIdType idType,
    required String idNumber,
  }) async {
    try {
      await remoteDataSource.postIdentityVerification(
        idType: idType,
        idNumber: idNumber,
      );
      return const Success(null);
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(ServerFailure('Could not verify identity number.'));
    }
  }

  @override
  Future<Result<int>> submitSelfieVerification({
    SelfieCapturePayload? payload,
  }) async {
    try {
      final score = await remoteDataSource.postSelfieVerification(
        payload: payload,
      );
      return Success(score);
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(ServerFailure('Selfie verification failed.'));
    }
  }

  @override
  Future<Result<IndividualKycSubmission>> createPinAndProvisionAccount({
    required String pin,
  }) async {
    try {
      final dto = await remoteDataSource.postCreatePin(pin: pin);
      return Success(dto.toEntity());
    } on AppException catch (e) {
      return Err(_mapException(e));
    } catch (_) {
      return const Err(ServerFailure('Could not create transaction PIN.'));
    }
  }
}
