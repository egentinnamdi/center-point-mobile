import 'package:center_point_mobile/core/error/failures.dart';
import 'package:center_point_mobile/core/result/result.dart';
import 'package:center_point_mobile/core/usecase/use_case.dart';
import 'package:center_point_mobile/features/business_suite/data/datasources/business_suite_remote_data_source.dart';
import 'package:center_point_mobile/features/business_suite/data/repositories/business_suite_repository_impl.dart';
import 'package:center_point_mobile/features/business_suite/domain/entities/business_suite_models.dart';
import 'package:center_point_mobile/features/business_suite/domain/usecases/business_suite_use_cases.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BusinessSuiteRepositoryImpl repository;

  setUp(() {
    repository = BusinessSuiteRepositoryImpl(
      remoteDataSource: StubBusinessSuiteRemoteDataSource(
        simulatedLatency: Duration.zero,
      ),
    );
  });

  group('Phase 4 Business Suite UseCases', () {
    test('GetBusinessOverviewUseCase returns seeded Okafor Ventures snapshot',
        () async {
      final useCase = GetBusinessOverviewUseCase(repository);
      final res = await useCase(const NoParams());

      expect(res, isA<Success<BusinessSuiteSnapshot>>());
      final data = (res as Success<BusinessSuiteSnapshot>).value;
      expect(data.businessName, 'Okafor Ventures Ltd');
      expect(data.balanceKobo, 486230000);
      expect(data.teamMembers.length, 4);
      expect(data.approvals.length, 3);
      expect(data.monthlyStatements.length, 3);
    });

    test('InviteTeamMemberUseCase validates name and work email', () async {
      final useCase = InviteTeamMemberUseCase(repository);
      final badEmail = await useCase(
        const InviteTeamMemberParams(
          name: 'Kola Adeyemi',
          email: 'invalid-email',
          role: BusinessTeamRole.approver,
        ),
      );
      expect(badEmail, isA<Err<BusinessTeamMember>>());
      expect((badEmail as Err<BusinessTeamMember>).failure,
          isA<ValidationFailure>());

      final ok = await useCase(
        const InviteTeamMemberParams(
          name: 'Kola Adeyemi',
          email: 'kola@okaforventures.ng',
          role: BusinessTeamRole.approver,
        ),
      );
      expect(ok, isA<Success<BusinessTeamMember>>());
      expect((ok as Success<BusinessTeamMember>).value.initials, 'KA');
    });

    test('UpdateApprovalRuleUseCase enforces threshold >= ₦50,000', () async {
      final useCase = UpdateApprovalRuleUseCase(repository);
      final tooLow = await useCase(
        const UpdateApprovalRuleParams(
          thresholdNaira: 10000,
          requiredApprovals: 2,
        ),
      );
      expect(tooLow, isA<Err<BusinessApprovalRule>>());

      final ok = await useCase(
        const UpdateApprovalRuleParams(
          thresholdNaira: 1000000,
          requiredApprovals: 3,
        ),
      );
      expect(ok, isA<Success<BusinessApprovalRule>>());
      expect((ok as Success<BusinessApprovalRule>).value.thresholdNaira,
          1000000);
    });

    test('SubmitBulkTransferUseCase checks balance and queues pending approval',
        () async {
      final overview = (await GetBusinessOverviewUseCase(repository)(
        const NoParams(),
      ) as Success<BusinessSuiteSnapshot>)
          .value;
      final useCase = SubmitBulkTransferUseCase(repository);

      final overdraft = await useCase(
        SubmitBulkTransferParams(
          batch: overview.bulkBatch,
          availableBalanceKobo: 100000,
        ),
      );
      expect(overdraft, isA<Err<BusinessApprovalItem>>());

      final ok = await useCase(
        SubmitBulkTransferParams(
          batch: overview.bulkBatch,
          availableBalanceKobo: overview.balanceKobo,
        ),
      );
      expect(ok, isA<Success<BusinessApprovalItem>>());
      expect((ok as Success<BusinessApprovalItem>).value.status,
          BusinessApprovalStatus.pending);
    });

    test('DecideApprovalUseCase approves or declines pending item', () async {
      final overview = (await GetBusinessOverviewUseCase(repository)(
        const NoParams(),
      ) as Success<BusinessSuiteSnapshot>)
          .value;
      final useCase = DecideApprovalUseCase(repository);

      final approved = await useCase(
        DecideApprovalParams(item: overview.approvals.first, approve: true),
      );
      expect(approved, isA<Success<BusinessApprovalItem>>());
      expect((approved as Success<BusinessApprovalItem>).value.status,
          BusinessApprovalStatus.approved);

      final declined = await useCase(
        DecideApprovalParams(item: overview.approvals[1], approve: false),
      );
      expect(declined, isA<Success<BusinessApprovalItem>>());
      expect((declined as Success<BusinessApprovalItem>).value.status,
          BusinessApprovalStatus.declined);
    });

    test('GenerateBusinessStatementUseCase confirms export format', () async {
      final useCase = GenerateBusinessStatementUseCase(repository);
      final res = await useCase(
        const GenerateStatementParams(
          fromDate: '01 Jul 2026',
          toDate: '26 Oct 2026',
          format: StatementExportFormat.csv,
        ),
      );
      expect(res, isA<Success<String>>());
      expect((res as Success<String>).value, contains('CSV statement'));
    });
  });
}
