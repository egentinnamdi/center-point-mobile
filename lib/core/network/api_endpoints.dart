/// Centralized REST API path constants for backend integration across all phases.
abstract final class ApiEndpoints {
  // Phase 1: Auth & Onboarding
  static const String checkSession = '/v1/auth/session';
  static const String requestOtp = '/v1/auth/otp/request';
  static const String resendOtp = '/v1/auth/otp/resend';
  static const String verifyOtp = '/v1/auth/otp/verify';

  // Phase 2: Individual KYC, Business KYB & PND Compliance
  static const String kycPersonalDetails = '/v1/kyc/individual/details';
  static const String kycVerifyIdentity = '/v1/kyc/individual/identity';
  static const String kycUploadSelfie = '/v1/kyc/individual/selfie';
  static const String kycCreatePin = '/v1/kyc/individual/pin';
  static const String kybBusinessDetails = '/v1/kyb/business/details';
  static const String kybAddressTax = '/v1/kyb/business/address-tax';
  static const String kybDirectors = '/v1/kyb/business/directors';
  static const String kybUploadDocument = '/v1/kyb/business/documents';
  static const String kybSubmitApplication = '/v1/kyb/business/submit';
  static const String pndVerificationStatus = '/v1/compliance/pnd-status';

  // Phase 3: Core Personal Banking
  static const String accountProfile = '/v1/accounts/me';
  static const String nipNameEnquiry = '/v1/transfers/name-enquiry';
  static const String beneficiaries = '/v1/transfers/beneficiaries';
  static const String executeTransfer = '/v1/transfers/send';
  static const String buyAirtime = '/v1/vas/airtime';
  static const String dataBundles = '/v1/vas/data-bundles';
  static const String buyData = '/v1/vas/data';
  static const String verifyElectricityMeter = '/v1/vas/electricity/verify';
  static const String payElectricity = '/v1/vas/electricity/pay';
  static const String transactions = '/v1/transactions';
  static const String cardsWaitlist = '/v1/cards/waitlist';
  static const String notifications = '/v1/notifications';

  // Phase 4: Business Suite
  static const String businessDashboard = '/v1/business/overview';
  static const String businessTeam = '/v1/business/team';
  static const String businessApprovalRule = '/v1/business/approval-rule';
  static const String bulkTransferValidate = '/v1/business/bulk-transfers/validate';
  static const String bulkTransferSubmit = '/v1/business/bulk-transfers/submit';
  static const String businessApprovals = '/v1/business/approvals';
  static const String businessStatements = '/v1/business/statements';
}
