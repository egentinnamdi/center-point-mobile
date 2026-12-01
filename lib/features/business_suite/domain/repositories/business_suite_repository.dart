import '../../../../core/result/result.dart';
import '../entities/business_suite_models.dart';

/// Pure-Dart domain repository contract for Business Suite (`BIZ-01..05`).
abstract interface class BusinessSuiteRepository {
  Future<Result<BusinessSuiteSnapshot>> getOverview();

  Future<Result<BusinessTeamMember>> inviteTeamMember({
    required String name,
    required String email,
    required BusinessTeamRole role,
  });

  Future<Result<BusinessApprovalRule>> updateApprovalRule({
    required int thresholdNaira,
    required int requiredApprovals,
  });

  Future<Result<BusinessApprovalItem>> submitBulkTransfer({
    required BulkTransferBatch batch,
  });

  Future<Result<BusinessApprovalItem>> decideApproval({
    required BusinessApprovalItem item,
    required bool approve,
  });

  Future<Result<String>> generateStatement({
    required String fromDate,
    required String toDate,
    required StatementExportFormat format,
  });
}
