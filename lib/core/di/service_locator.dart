import '../../features/account/data/datasources/account_remote_data_source.dart';
import '../../features/account/data/repositories/account_repository_impl.dart';
import '../../features/account/domain/repositories/account_repository.dart';
import '../../features/account/domain/usecases/get_account_profile_use_case.dart';
import '../../features/banking/data/datasources/banking_remote_data_source.dart';
import '../../features/banking/data/repositories/banking_repository_impl.dart';
import '../../features/banking/domain/repositories/banking_repository.dart';
import '../../features/banking/domain/usecases/banking_use_cases.dart';
import '../../features/banking/presentation/controllers/banking_controller.dart';
import '../../features/business_suite/data/datasources/business_suite_remote_data_source.dart';
import '../../features/business_suite/data/repositories/business_suite_repository_impl.dart';
import '../../features/business_suite/domain/repositories/business_suite_repository.dart';
import '../../features/business_suite/domain/usecases/business_suite_use_cases.dart';
import '../../features/business_suite/presentation/controllers/business_suite_controller.dart';
import '../../features/kyb_business/data/datasources/business_kyb_remote_data_source.dart';
import '../../features/kyb_business/data/repositories/business_kyb_repository_impl.dart';
import '../../features/kyb_business/domain/repositories/business_kyb_repository.dart';
import '../../features/kyb_business/domain/usecases/business_kyb_use_cases.dart';
import '../../features/kyb_business/presentation/controllers/business_kyb_controller.dart';
import '../../features/kyc_individual/data/datasources/individual_kyc_remote_data_source.dart';
import '../../features/kyc_individual/data/repositories/individual_kyc_repository_impl.dart';
import '../../features/kyc_individual/domain/repositories/individual_kyc_repository.dart';
import '../../features/kyc_individual/domain/usecases/complete_kyc_use_cases.dart';
import '../../features/kyc_individual/domain/usecases/submit_personal_details_use_case.dart';
import '../../features/kyc_individual/domain/usecases/verify_identity_number_use_case.dart';
import '../../features/kyc_individual/presentation/controllers/individual_kyc_controller.dart';
import '../../features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/domain/usecases/check_session_use_case.dart';
import '../../features/onboarding/domain/usecases/request_otp_use_case.dart';
import '../../features/onboarding/domain/usecases/resend_otp_use_case.dart';
import '../../features/onboarding/domain/usecases/verify_otp_use_case.dart';
import '../../features/onboarding/presentation/controllers/onboarding_controller.dart';
import '../../features/pnd_compliance/data/datasources/pnd_compliance_remote_data_source.dart';
import '../../features/pnd_compliance/data/repositories/pnd_compliance_repository_impl.dart';
import '../../features/pnd_compliance/domain/repositories/pnd_compliance_repository.dart';
import '../../features/pnd_compliance/domain/usecases/get_pnd_compliance_snapshot_use_case.dart';
import '../../features/pnd_compliance/presentation/controllers/pnd_compliance_controller.dart';

/// Composition Root wiring Data -> Domain -> Presentation across all mobile phases (Phases 1–4).
final class ServiceLocator {
  ServiceLocator({
    Duration stubLatency = const Duration(milliseconds: 200),
    OnboardingRemoteDataSource? onboardingRemoteDataSource,
    AccountRemoteDataSource? accountRemoteDataSource,
    IndividualKycRemoteDataSource? individualKycRemoteDataSource,
    BusinessKybRemoteDataSource? businessKybRemoteDataSource,
    PndComplianceRemoteDataSource? pndComplianceRemoteDataSource,
    BankingRemoteDataSource? bankingRemoteDataSource,
    BusinessSuiteRemoteDataSource? businessSuiteRemoteDataSource,
  }) {
    // Repositories
    onboardingRepository = OnboardingRepositoryImpl(
      remoteDataSource: onboardingRemoteDataSource ??
          StubOnboardingRemoteDataSource(simulatedLatency: stubLatency),
    );
    accountRepository = AccountRepositoryImpl(
      remoteDataSource:
          accountRemoteDataSource ?? StubAccountRemoteDataSource(),
    );
    individualKycRepository = IndividualKycRepositoryImpl(
      remoteDataSource: individualKycRemoteDataSource ??
          StubIndividualKycRemoteDataSource(simulatedLatency: stubLatency),
    );
    businessKybRepository = BusinessKybRepositoryImpl(
      remoteDataSource: businessKybRemoteDataSource ??
          StubBusinessKybRemoteDataSource(simulatedLatency: stubLatency),
    );
    pndComplianceRepository = PndComplianceRepositoryImpl(
      remoteDataSource: pndComplianceRemoteDataSource ??
          StubPndComplianceRemoteDataSource(simulatedLatency: stubLatency),
    );
    bankingRepository = BankingRepositoryImpl(
      remoteDataSource: bankingRemoteDataSource ??
          StubBankingRemoteDataSource(simulatedLatency: stubLatency),
    );
    businessSuiteRepository = BusinessSuiteRepositoryImpl(
      remoteDataSource: businessSuiteRemoteDataSource ??
          StubBusinessSuiteRemoteDataSource(simulatedLatency: stubLatency),
    );

    // Phase 1 UseCases & Controller
    checkSessionUseCase = CheckSessionUseCase(onboardingRepository);
    requestOtpUseCase = RequestOtpUseCase(onboardingRepository);
    resendOtpUseCase = ResendOtpUseCase(onboardingRepository);
    verifyOtpUseCase = VerifyOtpUseCase(onboardingRepository);
    getAccountProfileUseCase = GetAccountProfileUseCase(accountRepository);

    onboardingController = OnboardingController(
      checkSessionUseCase: checkSessionUseCase,
      requestOtpUseCase: requestOtpUseCase,
      resendOtpUseCase: resendOtpUseCase,
      verifyOtpUseCase: verifyOtpUseCase,
    );

    // Phase 2 UseCases & Controllers
    individualKycController = IndividualKycController(
      submitPersonalDetailsUseCase:
          SubmitPersonalDetailsUseCase(individualKycRepository),
      verifyIdentityNumberUseCase:
          VerifyIdentityNumberUseCase(individualKycRepository),
      captureSelfieMatchUseCase:
          CaptureSelfieMatchUseCase(individualKycRepository),
      createTransactionPinUseCase:
          CreateTransactionPinUseCase(individualKycRepository),
    );

    businessKybController = BusinessKybController(
      saveBusinessDetailsUseCase:
          SaveBusinessDetailsUseCase(businessKybRepository),
      saveBusinessAddressTaxUseCase:
          SaveBusinessAddressTaxUseCase(businessKybRepository),
      inviteDirectorUseCase: InviteDirectorUseCase(businessKybRepository),
      uploadBusinessDocumentUseCase:
          UploadBusinessDocumentUseCase(businessKybRepository),
      submitBusinessKybUseCase: SubmitBusinessKybUseCase(businessKybRepository),
    );

    pndComplianceController = PndComplianceController(
      getPndComplianceSnapshotUseCase:
          GetPndComplianceSnapshotUseCase(pndComplianceRepository),
    );

    // Phase 3 UseCases & Controller
    bankingController = BankingController(
      getBankingDashboardUseCase:
          GetBankingDashboardUseCase(bankingRepository),
      resolveNipRecipientUseCase:
          ResolveNipRecipientUseCase(bankingRepository),
      executeTransferUseCase: ExecuteTransferUseCase(bankingRepository),
      purchaseAirtimeUseCase: PurchaseAirtimeUseCase(bankingRepository),
      purchaseDataBundleUseCase: PurchaseDataBundleUseCase(bankingRepository),
      verifyElectricityMeterUseCase:
          VerifyElectricityMeterUseCase(bankingRepository),
      payElectricityUseCase: PayElectricityUseCase(bankingRepository),
      joinCardWaitlistUseCase: JoinCardWaitlistUseCase(bankingRepository),
    );

    // Phase 4 UseCases & Controller
    businessSuiteController = BusinessSuiteController(
      getBusinessOverviewUseCase:
          GetBusinessOverviewUseCase(businessSuiteRepository),
      inviteTeamMemberUseCase:
          InviteTeamMemberUseCase(businessSuiteRepository),
      updateApprovalRuleUseCase:
          UpdateApprovalRuleUseCase(businessSuiteRepository),
      submitBulkTransferUseCase:
          SubmitBulkTransferUseCase(businessSuiteRepository),
      decideApprovalUseCase: DecideApprovalUseCase(businessSuiteRepository),
      generateBusinessStatementUseCase:
          GenerateBusinessStatementUseCase(businessSuiteRepository),
    );
  }

  late final OnboardingRepository onboardingRepository;
  late final AccountRepository accountRepository;
  late final IndividualKycRepository individualKycRepository;
  late final BusinessKybRepository businessKybRepository;
  late final PndComplianceRepository pndComplianceRepository;
  late final BankingRepository bankingRepository;
  late final BusinessSuiteRepository businessSuiteRepository;

  late final CheckSessionUseCase checkSessionUseCase;
  late final RequestOtpUseCase requestOtpUseCase;
  late final ResendOtpUseCase resendOtpUseCase;
  late final VerifyOtpUseCase verifyOtpUseCase;
  late final GetAccountProfileUseCase getAccountProfileUseCase;

  late final OnboardingController onboardingController;
  late final IndividualKycController individualKycController;
  late final BusinessKybController businessKybController;
  late final PndComplianceController pndComplianceController;
  late final BankingController bankingController;
  late final BusinessSuiteController businessSuiteController;

  void dispose() {
    onboardingController.dispose();
    individualKycController.dispose();
    businessKybController.dispose();
    pndComplianceController.dispose();
    bankingController.dispose();
    businessSuiteController.dispose();
  }
}
