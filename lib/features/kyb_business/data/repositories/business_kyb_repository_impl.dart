import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/business_kyb_models.dart';
import '../../domain/repositories/business_kyb_repository.dart';
import '../datasources/business_kyb_remote_data_source.dart';

/// Concrete [BusinessKybRepository] bridging DataSources to pure Domain.
final class BusinessKybRepositoryImpl implements BusinessKybRepository {
  BusinessKybRepositoryImpl({required this.remoteDataSource});

  final BusinessKybRemoteDataSource remoteDataSource;

  @override
  Future<Result<void>> saveBusinessDetails({
    required String businessName,
    required String businessType,
    required String rcNumber,
    required String industry,
    required String businessEmail,
  }) async {
    try {
      await remoteDataSource.postBusinessDetails(
        businessName: businessName,
        businessType: businessType,
        rcNumber: rcNumber,
        industry: industry,
        businessEmail: businessEmail,
      );
      return const Success(null);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not save business details.'));
    }
  }

  @override
  Future<Result<void>> saveAddressAndTax({
    required String registeredAddress,
    required String stateLga,
    required String tin,
    required String expectedMonthlyVolume,
  }) async {
    try {
      await remoteDataSource.postAddressAndTax(
        registeredAddress: registeredAddress,
        stateLga: stateLga,
        tin: tin,
        expectedMonthlyVolume: expectedMonthlyVolume,
      );
      return const Success(null);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not save address and tax info.'));
    }
  }

  @override
  Future<Result<BusinessDirector>> inviteDirector({
    required String fullName,
    required int sharePercent,
    required String emailOrPhone,
  }) async {
    try {
      final director = await remoteDataSource.postInviteDirector(
        fullName: fullName,
        sharePercent: sharePercent,
        emailOrPhone: emailOrPhone,
      );
      return Success(director);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not invite director.'));
    }
  }

  @override
  Future<Result<BusinessDocumentItem>> uploadDocument({
    required BusinessDocumentItem document,
  }) async {
    try {
      final updated = await remoteDataSource.postUploadDocument(
        document: document,
      );
      return Success(updated);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Document upload failed.'));
    }
  }

  @override
  Future<Result<BusinessKybSubmission>> submitKybApplication({
    required String businessName,
    required bool authorizedConfirmed,
  }) async {
    try {
      final submission = await remoteDataSource.postSubmitKyb(
        businessName: businessName,
      );
      return Success(submission);
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Could not submit KYB application.'));
    }
  }
}
