import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/business_suite_models.dart';
import '../../domain/repositories/business_suite_repository.dart';
import '../datasources/business_suite_remote_data_source.dart';

/// Data-layer repository implementation for Phase 4 Business Suite (`BIZ-01..05`).
final class BusinessSuiteRepositoryImpl implements BusinessSuiteRepository {
  const BusinessSuiteRepositoryImpl({required this.remoteDataSource});

  final BusinessSuiteRemoteDataSource remoteDataSource;

  @override
  Future<Result<BusinessSuiteSnapshot>> getOverview() =>
      _guard(() => remoteDataSource.fetchOverview());

  @override
  Future<Result<BusinessTeamMember>> inviteTeamMember({
    required String name,
    required String email,
    required BusinessTeamRole role,
  }) =>
      _guard(
        () => remoteDataSource.postInviteTeamMember(
          name: name,
          email: email,
          role: role,
        ),
      );

  @override
  Future<Result<BusinessApprovalRule>> updateApprovalRule({
    required int thresholdNaira,
    required int requiredApprovals,
  }) =>
      _guard(
        () => remoteDataSource.putApprovalRule(
          thresholdNaira: thresholdNaira,
          requiredApprovals: requiredApprovals,
        ),
      );

  @override
  Future<Result<BusinessApprovalItem>> submitBulkTransfer({
    required BulkTransferBatch batch,
  }) =>
      _guard(() => remoteDataSource.postSubmitBulkTransfer(batch: batch));

  @override
  Future<Result<BusinessApprovalItem>> decideApproval({
    required BusinessApprovalItem item,
    required bool approve,
  }) =>
      _guard(
        () => remoteDataSource.postDecideApproval(
          item: item,
          approve: approve,
        ),
      );

  @override
  Future<Result<String>> generateStatement({
    required String fromDate,
    required String toDate,
    required StatementExportFormat format,
  }) =>
      _guard(
        () => remoteDataSource.postGenerateStatement(
          fromDate: fromDate,
          toDate: toDate,
          format: format,
        ),
      );

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }
}
