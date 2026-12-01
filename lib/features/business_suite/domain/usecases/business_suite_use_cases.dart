import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/business_suite_models.dart';
import '../repositories/business_suite_repository.dart';

final class GetBusinessOverviewUseCase
    implements UseCase<BusinessSuiteSnapshot, NoParams> {
  const GetBusinessOverviewUseCase(this.repository);
  final BusinessSuiteRepository repository;

  @override
  Future<Result<BusinessSuiteSnapshot>> call(NoParams params) {
    return repository.getOverview();
  }
}

final class InviteTeamMemberParams {
  const InviteTeamMemberParams({
    required this.name,
    required this.email,
    required this.role,
  });

  final String name;
  final String email;
  final BusinessTeamRole role;
}

final class InviteTeamMemberUseCase
    implements UseCase<BusinessTeamMember, InviteTeamMemberParams> {
  const InviteTeamMemberUseCase(this.repository);
  final BusinessSuiteRepository repository;

  @override
  Future<Result<BusinessTeamMember>> call(InviteTeamMemberParams params) async {
    if (params.name.trim().length < 2) {
      return const Err(ValidationFailure('Enter the team member\'s full name.'));
    }
    if (!params.email.contains('@') || !params.email.contains('.')) {
      return const Err(ValidationFailure('Enter a valid work email address.'));
    }
    return repository.inviteTeamMember(
      name: params.name.trim(),
      email: params.email.trim(),
      role: params.role,
    );
  }
}

final class UpdateApprovalRuleParams {
  const UpdateApprovalRuleParams({
    required this.thresholdNaira,
    required this.requiredApprovals,
  });

  final int thresholdNaira;
  final int requiredApprovals;
}

final class UpdateApprovalRuleUseCase
    implements UseCase<BusinessApprovalRule, UpdateApprovalRuleParams> {
  const UpdateApprovalRuleUseCase(this.repository);
  final BusinessSuiteRepository repository;

  @override
  Future<Result<BusinessApprovalRule>> call(
    UpdateApprovalRuleParams params,
  ) async {
    if (params.thresholdNaira < 50000) {
      return const Err(
        ValidationFailure('Approval threshold must be at least ₦50,000.'),
      );
    }
    if (params.requiredApprovals < 1 || params.requiredApprovals > 4) {
      return const Err(
        ValidationFailure('Required approvals must be between 1 and 4.'),
      );
    }
    return repository.updateApprovalRule(
      thresholdNaira: params.thresholdNaira,
      requiredApprovals: params.requiredApprovals,
    );
  }
}

final class SubmitBulkTransferParams {
  const SubmitBulkTransferParams({
    required this.batch,
    required this.availableBalanceKobo,
  });

  final BulkTransferBatch batch;
  final int availableBalanceKobo;
}

final class SubmitBulkTransferUseCase
    implements UseCase<BusinessApprovalItem, SubmitBulkTransferParams> {
  const SubmitBulkTransferUseCase(this.repository);
  final BusinessSuiteRepository repository;

  @override
  Future<Result<BusinessApprovalItem>> call(
    SubmitBulkTransferParams params,
  ) async {
    if (params.batch.totalRecipientsCount <= 0) {
      return const Err(
        ValidationFailure('Upload a CSV with at least one valid recipient.'),
      );
    }
    if (params.batch.totalNaira * 100 > params.availableBalanceKobo) {
      return const Err(
        ValidationFailure('Insufficient business balance for this bulk batch.'),
      );
    }
    return repository.submitBulkTransfer(batch: params.batch);
  }
}

final class DecideApprovalParams {
  const DecideApprovalParams({
    required this.item,
    required this.approve,
  });

  final BusinessApprovalItem item;
  final bool approve;
}

final class DecideApprovalUseCase
    implements UseCase<BusinessApprovalItem, DecideApprovalParams> {
  const DecideApprovalUseCase(this.repository);
  final BusinessSuiteRepository repository;

  @override
  Future<Result<BusinessApprovalItem>> call(DecideApprovalParams params) async {
    if (params.item.status != BusinessApprovalStatus.pending) {
      return const Err(
        ValidationFailure('This approval request has already been decided.'),
      );
    }
    return repository.decideApproval(
      item: params.item,
      approve: params.approve,
    );
  }
}

final class GenerateStatementParams {
  const GenerateStatementParams({
    required this.fromDate,
    required this.toDate,
    required this.format,
  });

  final String fromDate;
  final String toDate;
  final StatementExportFormat format;
}

final class GenerateBusinessStatementUseCase
    implements UseCase<String, GenerateStatementParams> {
  const GenerateBusinessStatementUseCase(this.repository);
  final BusinessSuiteRepository repository;

  @override
  Future<Result<String>> call(GenerateStatementParams params) async {
    if (params.fromDate.trim().isEmpty || params.toDate.trim().isEmpty) {
      return const Err(ValidationFailure('Select a valid date range.'));
    }
    return repository.generateStatement(
      fromDate: params.fromDate,
      toDate: params.toDate,
      format: params.format,
    );
  }
}
