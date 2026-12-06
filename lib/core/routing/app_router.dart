import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../features/banking/presentation/pages/add_money_page.dart';
import '../../features/banking/presentation/pages/banking_home_page.dart';
import '../../features/banking/presentation/pages/buy_airtime_page.dart';
import '../../features/banking/presentation/pages/buy_data_page.dart';
import '../../features/banking/presentation/pages/cards_waitlist_page.dart';
import '../../features/banking/presentation/pages/main_banking_shell_page.dart';
import '../../features/banking/presentation/pages/notifications_page.dart';
import '../../features/banking/presentation/pages/pay_electricity_page.dart';
import '../../features/banking/presentation/pages/payments_hub_page.dart';
import '../../features/banking/presentation/pages/profile_settings_page.dart';
import '../../features/banking/presentation/pages/send_amount_page.dart';
import '../../features/banking/presentation/pages/send_recipient_page.dart';
import '../../features/banking/presentation/pages/transaction_details_page.dart';
import '../../features/banking/presentation/pages/transaction_history_page.dart';
import '../../features/banking/presentation/pages/transfer_success_page.dart';
import '../../features/business_suite/presentation/pages/business_approvals_page.dart';
import '../../features/business_suite/presentation/pages/business_bulk_transfer_page.dart';
import '../../features/business_suite/presentation/pages/business_home_page.dart';
import '../../features/business_suite/presentation/pages/business_statements_page.dart';
import '../../features/business_suite/presentation/pages/business_team_roles_page.dart';
import '../../features/kyb_business/presentation/pages/business_address_tax_page.dart';
import '../../features/kyb_business/presentation/pages/business_details_page.dart';
import '../../features/kyb_business/presentation/pages/business_directors_page.dart';
import '../../features/kyb_business/presentation/pages/business_documents_page.dart';
import '../../features/kyb_business/presentation/pages/business_review_submit_page.dart';
import '../../features/kyc_individual/presentation/pages/account_created_pnd_page.dart';
import '../../features/kyc_individual/presentation/pages/bvn_nin_page.dart';
import '../../features/kyc_individual/presentation/pages/create_pin_page.dart';
import '../../features/kyc_individual/presentation/pages/personal_details_page.dart';
import '../../features/kyc_individual/presentation/pages/selfie_verification_page.dart';
import '../../features/onboarding/presentation/pages/choose_account_type_page.dart';
import '../../features/onboarding/presentation/pages/phone_number_page.dart';
import '../../features/onboarding/presentation/pages/splash_page.dart';
import '../../features/onboarding/presentation/pages/verify_otp_page.dart';
import '../../features/onboarding/presentation/pages/welcome_page.dart';
import '../../features/pnd_compliance/presentation/pages/pnd_action_needed_page.dart';
import '../../features/pnd_compliance/presentation/pages/pnd_approved_page.dart';
import '../../features/pnd_compliance/presentation/pages/pnd_home_restricted_page.dart';
import '../../features/pnd_compliance/presentation/pages/pnd_verification_status_page.dart';
import '../../features/support/presentation/pages/support_chat_page.dart';
import '../di/service_locator.dart';
import 'app_routes.dart';

/// Builds the [GoRouter] wired to all 40 mobile screens across Phases 1–4.
GoRouter createAppRouter({
  required ServiceLocator serviceLocator,
  String initialLocation = AppRoutes.splash,
  Duration splashAutoNavigateDelay = const Duration(milliseconds: 1800),
}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
      // Phase 1: Onboarding (`ONB-01..05`)
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => SplashPage(
          controller: serviceLocator.onboardingController,
          autoNavigateDelay: splashAutoNavigateDelay,
        ),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => WelcomePage(
          controller: serviceLocator.onboardingController,
        ),
      ),
      GoRoute(
        path: AppRoutes.chooseAccountType,
        builder: (context, state) => ChooseAccountTypePage(
          controller: serviceLocator.onboardingController,
        ),
      ),
      GoRoute(
        path: AppRoutes.phoneNumber,
        builder: (context, state) => PhoneNumberPage(
          controller: serviceLocator.onboardingController,
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        builder: (context, state) => VerifyOtpPage(
          controller: serviceLocator.onboardingController,
        ),
      ),

      // Phase 2A: Individual KYC (`IND-01..05`)
      GoRoute(
        path: AppRoutes.indPersonalDetails,
        builder: (context, state) => PersonalDetailsPage(
          controller: serviceLocator.individualKycController,
        ),
      ),
      GoRoute(
        path: AppRoutes.indBvnNin,
        builder: (context, state) => BvnNinPage(
          controller: serviceLocator.individualKycController,
        ),
      ),
      GoRoute(
        path: AppRoutes.indSelfieVerification,
        builder: (context, state) => SelfieVerificationPage(
          controller: serviceLocator.individualKycController,
        ),
      ),
      GoRoute(
        path: AppRoutes.indCreatePin,
        builder: (context, state) => CreatePinPage(
          controller: serviceLocator.individualKycController,
        ),
      ),
      GoRoute(
        path: AppRoutes.indAccountCreatedPnd,
        builder: (context, state) => AccountCreatedPndPage(
          controller: serviceLocator.individualKycController,
        ),
      ),

      // Phase 2B: Business KYB (`BUS-01..05`)
      GoRoute(
        path: AppRoutes.busDetails,
        builder: (context, state) => BusinessDetailsPage(
          controller: serviceLocator.businessKybController,
        ),
      ),
      GoRoute(
        path: AppRoutes.busAddressTax,
        builder: (context, state) => BusinessAddressTaxPage(
          controller: serviceLocator.businessKybController,
        ),
      ),
      GoRoute(
        path: AppRoutes.busDirectors,
        builder: (context, state) => BusinessDirectorsPage(
          controller: serviceLocator.businessKybController,
        ),
      ),
      GoRoute(
        path: AppRoutes.busDocuments,
        builder: (context, state) => BusinessDocumentsPage(
          controller: serviceLocator.businessKybController,
        ),
      ),
      GoRoute(
        path: AppRoutes.busReviewSubmit,
        builder: (context, state) => BusinessReviewSubmitPage(
          controller: serviceLocator.businessKybController,
        ),
      ),

      // Phase 2C: PND Compliance (`PND-01..05`, `PND-02` is a bottom sheet)
      GoRoute(
        path: AppRoutes.pndHomeRestricted,
        builder: (context, state) => PndHomeRestrictedPage(
          controller: serviceLocator.pndComplianceController,
        ),
      ),
      GoRoute(
        path: AppRoutes.pndVerificationStatus,
        builder: (context, state) => PndVerificationStatusPage(
          controller: serviceLocator.pndComplianceController,
        ),
      ),
      GoRoute(
        path: AppRoutes.pndActionNeeded,
        builder: (context, state) => PndActionNeededPage(
          controller: serviceLocator.pndComplianceController,
        ),
      ),
      GoRoute(
        path: AppRoutes.pndApproved,
        builder: (context, state) => const PndApprovedPage(),
      ),

      // Phase 3: Persistent 5-Tab Core Banking Shell (`APP-01`, `APP-11`, `APP-09`, `APP-13`, `APP-14`)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainBankingShellPage(
          navigationShell: navigationShell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.appHome,
                builder: (context, state) => BankingHomePage(
                  controller: serviceLocator.bankingController,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.paymentsHub,
                builder: (context, state) => PaymentsHubPage(
                  controller: serviceLocator.bankingController,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                builder: (context, state) => TransactionHistoryPage(
                  controller: serviceLocator.bankingController,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cards,
                builder: (context, state) => CardsWaitlistPage(
                  controller: serviceLocator.bankingController,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => ProfileSettingsPage(
                  controller: serviceLocator.bankingController,
                  onLogout: () async {
                    await serviceLocator.onboardingController.logout();
                    serviceLocator.individualKycController.reset();
                  },
                ),
              ),
            ],
          ),
        ],
      ),

      // Phase 3: Stacked Full-Screen Core Banking Flows (`APP-02..08`, `APP-10`, `APP-12`, `APP-15`)
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.sendRecipient,
        builder: (context, state) => SendRecipientPage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.sendAmount,
        builder: (context, state) => SendAmountPage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.transferSuccess,
        builder: (context, state) => TransferSuccessPage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.buyAirtime,
        builder: (context, state) => BuyAirtimePage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.buyData,
        builder: (context, state) => BuyDataPage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.payElectricity,
        builder: (context, state) => PayElectricityPage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.transactionDetails,
        builder: (context, state) => TransactionDetailsPage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.addMoney,
        builder: (context, state) => AddMoneyPage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.notifications,
        builder: (context, state) => NotificationsPage(
          controller: serviceLocator.bankingController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.supportChat,
        builder: (context, state) => SupportChatPage(
          controller: serviceLocator.supportChatController,
        ),
      ),

      // Phase 4: Business Suite (`BIZ-01..05`)
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.bizHome,
        builder: (context, state) => BusinessHomePage(
          controller: serviceLocator.businessSuiteController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.bizTeamRoles,
        builder: (context, state) => BusinessTeamRolesPage(
          controller: serviceLocator.businessSuiteController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.bizBulkTransfer,
        builder: (context, state) => BusinessBulkTransferPage(
          controller: serviceLocator.businessSuiteController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.bizApprovals,
        builder: (context, state) => BusinessApprovalsPage(
          controller: serviceLocator.businessSuiteController,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.bizStatements,
        builder: (context, state) => BusinessStatementsPage(
          controller: serviceLocator.businessSuiteController,
        ),
      ),
    ],
  );
}
