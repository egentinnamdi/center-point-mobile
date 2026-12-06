/// Step state inside the vertical verification timeline (`PND-03`).
enum VerificationStepState {
  completed,
  inProgress,
  locked,
}

/// Single step in the compliance verification tracker (`PND-03`).
final class VerificationTimelineStep {
  const VerificationTimelineStep({
    required this.title,
    required this.subtitle,
    required this.state,
  });

  final String title;
  final String subtitle;
  final VerificationStepState state;
}

/// Recent activity row displayed on the PND restricted home (`PND-01`).
final class PndActivityItem {
  const PndActivityItem({
    required this.title,
    required this.subtitle,
    this.amountLabel,
    this.initials,
    this.isCredit = false,
  });

  final String title;
  final String subtitle;
  final String? amountLabel;
  final String? initials;
  final bool isCredit;
}

/// Pure-Dart aggregate snapshot for PND compliance states (`PND-01..05`).
final class PndComplianceSnapshot {
  const PndComplianceSnapshot({
    required this.accountHolderName,
    required this.initials,
    required this.accountNumber,
    required this.bankName,
    required this.balanceFormatted,
    required this.statusBadgeLabel,
    required this.actionReason,
    required this.actionTip,
    required this.actionBadgeLabel,
    required this.timelineSteps,
    required this.recentActivities,
    this.pndActive = true,
    this.reviewStatus = 'pending_review',
    this.reviewNote,
  });

  final String accountHolderName;
  final String initials;
  final String accountNumber;
  final String bankName;
  final String balanceFormatted;
  final String statusBadgeLabel;
  final String actionReason;
  final String actionTip;
  final String actionBadgeLabel;
  final List<VerificationTimelineStep> timelineSteps;
  final List<PndActivityItem> recentActivities;
  final bool pndActive;
  final String reviewStatus;
  final String? reviewNote;
}
