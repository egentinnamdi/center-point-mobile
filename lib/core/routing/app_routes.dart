/// Route path constants for all 40 Center Point Mobile App screens (`1:3`).
abstract final class AppRoutes {
  // Group 1: Onboarding (`ONB-01..05`)
  static const String splash = '/';
  static const String welcome = '/onboarding/welcome';
  static const String chooseAccountType = '/onboarding/account-type';
  static const String phoneNumber = '/onboarding/phone';
  static const String verifyOtp = '/onboarding/otp';

  // Group 2: Individual KYC (`IND-01..05`)
  static const String indPersonalDetails = '/kyc/individual/personal-details';
  static const String indBvnNin = '/kyc/individual/bvn-nin';
  static const String indSelfieVerification = '/kyc/individual/selfie';
  static const String indCreatePin = '/kyc/individual/pin';
  static const String indAccountCreatedPnd = '/kyc/individual/created';

  // Group 3: Business KYB (`BUS-01..05`)
  static const String busDetails = '/kyb/business/details';
  static const String busAddressTax = '/kyb/business/address-tax';
  static const String busDirectors = '/kyb/business/directors';
  static const String busDocuments = '/kyb/business/documents';
  static const String busReviewSubmit = '/kyb/business/review';

  // Group 4: Verification & PND States (`PND-01..05`; `PND-02` is modal sheet)
  static const String pndHomeRestricted = '/pnd/home';
  static const String pndVerificationStatus = '/pnd/status';
  static const String pndActionNeeded = '/pnd/action-needed';
  static const String pndApproved = '/pnd/approved';

  // Group 5: Core Banking (`APP-01..15`; `APP-04` is modal sheet)
  static const String appHome = '/app/home';
  static const String sendRecipient = '/app/send/recipient';
  static const String sendAmount = '/app/send/amount';
  static const String transferSuccess = '/app/send/success';
  static const String buyAirtime = '/app/bills/airtime';
  static const String buyData = '/app/bills/data';
  static const String payElectricity = '/app/bills/electricity';
  static const String transactions = '/app/transactions';
  static const String transactionDetails = '/app/transactions/details';
  static const String paymentsHub = '/app/payments';
  static const String addMoney = '/app/add-money';
  static const String cards = '/app/cards';
  static const String profile = '/app/profile';
  static const String notifications = '/app/notifications';
  static const String supportChat = '/app/support';

  // Group 6: Business Suite (`BIZ-01..05`)
  static const String bizHome = '/biz/home';
  static const String bizTeamRoles = '/biz/team';
  static const String bizBulkTransfer = '/biz/bulk-transfer';
  static const String bizApprovals = '/biz/approvals';
  static const String bizStatements = '/biz/statements';
}
