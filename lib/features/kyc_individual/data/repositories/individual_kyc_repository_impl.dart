import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/individual_kyc_submission.dart';
import '../../domain/repositories/individual_kyc_repository.dart';
import '../datasources/individual_kyc_remote_data_source.dart';

/// Concrete [IndividualKycRepository] translating Data DTOs & [AppException]s.
final class IndividualKycRepositoryImpl implements IndividualKycRepository {
  IndividualKycRepositoryImpl({required this.remoteDataSource});

  final IndividualKycRemoteDataSource remoteDataSource;

  @override
  Future<Result<void>> savePersonalDetails({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String email,
    String? referralCode,
  }) async {
    try {
      await remoteDataSource.postPersonalDetails(
        firstName: firstName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
        email: email,
        referralCode: referralCode,
      );
      return const Success(null);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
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
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not verify identity number.'));
    }
  }

  @override
  Future<Result<int>> submitSelfieVerification() async {
    try {
      final score = await remoteDataSource.postSelfieVerification();
      return Success(score);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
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
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not create transaction PIN.'));
    }
  }
}
