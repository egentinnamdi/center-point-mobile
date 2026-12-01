import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/account_profile.dart';
import '../../domain/entities/verification_status.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_remote_data_source.dart';

/// Concrete [AccountRepository] mapping Data DTOs to Domain [AccountProfile].
final class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl({required this.remoteDataSource});

  final AccountRemoteDataSource remoteDataSource;

  @override
  Future<Result<AccountProfile>> getAccountProfile() async {
    try {
      final dto = await remoteDataSource.fetchAccountProfile();
      return Success(dto.toEntity());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Unable to load account profile.'));
    }
  }

  @override
  Future<Result<AccountProfile>> updateVerificationStatus(
    VerificationStatus status,
  ) async {
    try {
      final dto = await remoteDataSource.updateVerificationStatus(status);
      return Success(dto.toEntity());
    } on AppException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (_) {
      return const Err(ServerFailure('Unable to update verification status.'));
    }
  }
}
