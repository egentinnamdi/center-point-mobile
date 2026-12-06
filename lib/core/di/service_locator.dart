import 'package:http/http.dart' as http;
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
import '../../features/onboarding/domain/usecases/logout_use_case.dart';
import '../../features/onboarding/domain/usecases/request_otp_use_case.dart';
import '../../features/onboarding/domain/usecases/resend_otp_use_case.dart';
import '../../features/onboarding/domain/usecases/verify_otp_use_case.dart';
import '../../features/onboarding/presentation/controllers/onboarding_controller.dart';
import '../../features/pnd_compliance/data/datasources/pnd_compliance_remote_data_source.dart';
import '../../features/pnd_compliance/data/repositories/pnd_compliance_repository_impl.dart';
import '../../features/pnd_compliance/domain/repositories/pnd_compliance_repository.dart';
import '../../features/pnd_compliance/domain/usecases/get_pnd_compliance_snapshot_use_case.dart';
import '../../features/pnd_compliance/presentation/controllers/pnd_compliance_controller.dart';
import '../../features/support/data/datasources/support_remote_data_source.dart';
import '../../features/support/data/repositories/support_repository_impl.dart';
import '../../features/support/domain/repositories/support_repository.dart';
import '../../features/support/domain/usecases/support_use_cases.dart';
import '../../features/support/presentation/controllers/support_chat_controller.dart';
import '../network/auth_token_store.dart';
import '../network/cp_api_client.dart';

/// Composition Root wiring Data -> Domain -> Presentation across all mobile phases (Phases 1–4).
final class ServiceLocator {
  ServiceLocator({
    this.useLiveBackend = false,
    String? apiBaseUrl,
    http.Client? httpClient,
    AuthTokenStore? tokenStore,
    Duration stubLatency = const Duration(milliseconds: 200),
    bool? prefillDemoInputs,
    bool? useDeviceCamera,
    OnboardingRemoteDataSource? onboardingRemoteDataSource,
    AccountRemoteDataSource? accountRemoteDataSource,
    IndividualKycRemoteDataSource? individualKycRemoteDataSource,
    BusinessKybRemoteDataSource? businessKybRemoteDataSource,
    PndComplianceRemoteDataSource? pndComplianceRemoteDataSource,
    BankingRemoteDataSource? bankingRemoteDataSource,
    BusinessSuiteRemoteDataSource? businessSuiteRemoteDataSource,
    SupportRemoteDataSource? supportRemoteDataSource,
  }) {
    final resolvedPrefill = prefillDemoInputs ?? !useLiveBackend;
    final resolvedCamera = useDeviceCamera ?? useLiveBackend;

    authTokenStore = tokenStore ??
        (useLiveBackend
            ? SharedPrefsAuthTokenStore()
            : InMemoryAuthTokenStore());

    apiClient = CpApiClient(
      baseUrl: apiBaseUrl,
      httpClient: httpClient,
      tokenStore: authTokenStore,
    );

    final resolvedOnboardingDs = onboardingRemoteDataSource ??
        (useLiveBackend
            ? HttpOnboardingRemoteDataSource(
                apiClient: apiClient,
                tokenStore: authTokenStore,
              )
            : StubOnboardingRemoteDataSource(simulatedLatency: stubLatency));

    final resolvedIndividualKycDs = individualKycRemoteDataSource ??
        (useLiveBackend
            ? HttpIndividualKycRemoteDataSource(
                apiClient: apiClient,
                tokenStore: authTokenStore,
              )
            : StubIndividualKycRemoteDataSource(simulatedLatency: stubLatency));

    final resolvedPndDs = pndComplianceRemoteDataSource ??
        (useLiveBackend
            ? HttpPndComplianceRemoteDataSource(apiClient: apiClient)
            : StubPndComplianceRemoteDataSource(simulatedLatency: stubLatency));

    // Repositories
    onboardingRepository = OnboardingRepositoryImpl(
      remoteDataSource: resolvedOnboardingDs,
    );
    final resolvedAccountDs = accountRemoteDataSource ??
        (useLiveBackend
            ? HttpAccountRemoteDataSource(apiClient: apiClient)
            : StubAccountRemoteDataSource());
    accountRepository = AccountRepositoryImpl(
      remoteDataSource: resolvedAccountDs,
    );
    individualKycRepository = IndividualKycRepositoryImpl(
      remoteDataSource: resolvedIndividualKycDs,
    );
    final resolvedBusinessKybDs = businessKybRemoteDataSource ??
        (useLiveBackend
            ? HttpBusinessKybRemoteDataSource(
                apiClient: apiClient,
                tokenStore: authTokenStore,
              )
            : StubBusinessKybRemoteDataSource(simulatedLatency: stubLatency));
    businessKybRepository = BusinessKybRepositoryImpl(
      remoteDataSource: resolvedBusinessKybDs,
    );
    pndComplianceRepository = PndComplianceRepositoryImpl(
      remoteDataSource: resolvedPndDs,
    );
    final resolvedBankingDs = bankingRemoteDataSource ??
        (useLiveBackend
            ? HttpBankingRemoteDataSource(apiClient: apiClient)
            : StubBankingRemoteDataSource(simulatedLatency: stubLatency));

    bankingRepository = BankingRepositoryImpl(
      remoteDataSource: resolvedBankingDs,
    );
    final resolvedBusinessSuiteDs = businessSuiteRemoteDataSource ??
        (useLiveBackend
            ? HttpBusinessSuiteRemoteDataSource(apiClient: apiClient)
            : StubBusinessSuiteRemoteDataSource(simulatedLatency: stubLatency));
    businessSuiteRepository = BusinessSuiteRepositoryImpl(
      remoteDataSource: resolvedBusinessSuiteDs,
    );
    final resolvedSupportDs = supportRemoteDataSource ??
        (useLiveBackend
            ? HttpSupportRemoteDataSource(apiClient: apiClient)
            : StubSupportRemoteDataSource(simulatedLatency: stubLatency));
    supportRepository = SupportRepositoryImpl(
      remoteDataSource: resolvedSupportDs,
    );

    // Phase 1 UseCases & Controller
    checkSessionUseCase = CheckSessionUseCase(onboardingRepository);
    requestOtpUseCase = RequestOtpUseCase(onboardingRepository);
    resendOtpUseCase = ResendOtpUseCase(onboardingRepository);
    verifyOtpUseCase = VerifyOtpUseCase(onboardingRepository);
    logoutUseCase = LogoutUseCase(onboardingRepository);
    getAccountProfileUseCase = GetAccountProfileUseCase(accountRepository);

    onboardingController = OnboardingController(
      checkSessionUseCase: checkSessionUseCase,
      requestOtpUseCase: requestOtpUseCase,
      resendOtpUseCase: resendOtpUseCase,
      verifyOtpUseCase: verifyOtpUseCase,
      logoutUseCase: logoutUseCase,
      prefillDemoInputs: resolvedPrefill,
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
      prefillDemoInputs: resolvedPrefill,
      useDeviceCamera: resolvedCamera,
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
      prefillDemoInputs: resolvedPrefill,
      useDevicePicker: resolvedCamera,
    );

    pndComplianceController = PndComplianceController(
      getPndComplianceSnapshotUseCase:
          GetPndComplianceSnapshotUseCase(pndComplianceRepository),
      useLiveBackend: useLiveBackend,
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
      prefillDemoInputs: resolvedPrefill,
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
      prefillDemoInputs: resolvedPrefill,
    );

    supportChatController = SupportChatController(
      getSupportThreadUseCase: GetSupportThreadUseCase(supportRepository),
      sendSupportMessageUseCase: SendSupportMessageUseCase(supportRepository),
      startNewSupportConversationUseCase:
          StartNewSupportConversationUseCase(supportRepository),
      pollInterval:
          useLiveBackend ? const Duration(seconds: 4) : Duration.zero,
    );
  }

  final bool useLiveBackend;

  late final AuthTokenStore authTokenStore;
  late final CpApiClient apiClient;

  late final OnboardingRepository onboardingRepository;
  late final AccountRepository accountRepository;
  late final IndividualKycRepository individualKycRepository;
  late final BusinessKybRepository businessKybRepository;
  late final PndComplianceRepository pndComplianceRepository;
  late final BankingRepository bankingRepository;
  late final BusinessSuiteRepository businessSuiteRepository;
  late final SupportRepository supportRepository;

  late final CheckSessionUseCase checkSessionUseCase;
  late final RequestOtpUseCase requestOtpUseCase;
  late final ResendOtpUseCase resendOtpUseCase;
  late final VerifyOtpUseCase verifyOtpUseCase;
  late final LogoutUseCase logoutUseCase;
  late final GetAccountProfileUseCase getAccountProfileUseCase;

  late final OnboardingController onboardingController;
  late final IndividualKycController individualKycController;
  late final BusinessKybController businessKybController;
  late final PndComplianceController pndComplianceController;
  late final BankingController bankingController;
  late final BusinessSuiteController businessSuiteController;
  late final SupportChatController supportChatController;

  void dispose() {
    onboardingController.dispose();
    individualKycController.dispose();
    businessKybController.dispose();
    pndComplianceController.dispose();
    bankingController.dispose();
    businessSuiteController.dispose();
    supportChatController.dispose();
    apiClient.close();
  }
}
