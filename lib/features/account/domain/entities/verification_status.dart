/// Pure-Dart domain enumeration representing KYC/KYB & PND status (`PND-01..05`).
enum VerificationStatus {
  unverified,
  pendingReview,
  actionNeeded,
  approved,
}
