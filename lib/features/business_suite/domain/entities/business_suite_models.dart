/// Pure-Dart domain models for Phase 4 Business Suite (`BIZ-01..05`).
library;

enum BusinessTeamRole {
  owner('Owner'),
  admin('Admin'),
  approver('Approver'),
  viewer('Viewer');

  const BusinessTeamRole(this.label);
  final String label;
}

enum BusinessApprovalStatus {
  pending('Pending'),
  approved('Approved'),
  declined('Declined');

  const BusinessApprovalStatus(this.label);
  final String label;
}

enum StatementExportFormat {
  pdf('PDF'),
  csv('CSV'),
  excel('Excel');

  const StatementExportFormat(this.label);
  final String label;
}

final class WeeklyCollectionBar {
  const WeeklyCollectionBar({
    required this.dayLabel,
    required this.amountNaira,
    required this.relativeHeight,
    this.isHighlight = false,
  });

  final String dayLabel;
  final int amountNaira;
  final double relativeHeight;
  final bool isHighlight;
}

final class BusinessActivityEntry {
  const BusinessActivityEntry({
    required this.id,
    required this.initials,
    required this.title,
    required this.subtitle,
    required this.amountFormatted,
    required this.avatarBgHex,
    required this.avatarTextHex,
    this.isCredit = true,
  });

  final String id;
  final String initials;
  final String title;
  final String subtitle;
  final String amountFormatted;
  final int avatarBgHex;
  final int avatarTextHex;
  final bool isCredit;
}

final class BusinessTeamMember {
  const BusinessTeamMember({
    required this.id,
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.role,
    required this.avatarBgHex,
  });

  final String id;
  final String initials;
  final String name;
  final String subtitle;
  final BusinessTeamRole role;
  final int avatarBgHex;
}

final class BusinessApprovalRule {
  const BusinessApprovalRule({
    required this.thresholdNaira,
    required this.requiredApprovals,
    required this.approverRolesSummary,
  });

  final int thresholdNaira;
  final int requiredApprovals;
  final String approverRolesSummary;
}

final class BulkTransferRecipient {
  const BulkTransferRecipient({
    required this.id,
    required this.initials,
    required this.name,
    required this.bankShortName,
    required this.accountNumber,
    required this.amountNaira,
    required this.avatarBgHex,
  });

  final String id;
  final String initials;
  final String name;
  final String bankShortName;
  final String accountNumber;
  final int amountNaira;
  final int avatarBgHex;
}

final class BulkTransferBatch {
  const BulkTransferBatch({
    required this.fileName,
    required this.totalRecipientsCount,
    required this.previewRecipients,
    required this.subtotalNaira,
    required this.totalFeesNaira,
    required this.requiredApprovals,
  });

  final String fileName;
  final int totalRecipientsCount;
  final List<BulkTransferRecipient> previewRecipients;
  final int subtotalNaira;
  final int totalFeesNaira;
  final int requiredApprovals;

  int get totalNaira => subtotalNaira + totalFeesNaira;
  int get remainingRecipientsCount =>
      (totalRecipientsCount - previewRecipients.length).clamp(0, 999);
}

final class BusinessApprovalItem {
  const BusinessApprovalItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amountNaira,
    required this.requestedBy,
    required this.approvedCount,
    required this.requiredCount,
    required this.status,
  });

  final String id;
  final String title;
  final String subtitle;
  final int amountNaira;
  final String requestedBy;
  final int approvedCount;
  final int requiredCount;
  final BusinessApprovalStatus status;

  BusinessApprovalItem copyWith({
    int? approvedCount,
    BusinessApprovalStatus? status,
  }) {
    return BusinessApprovalItem(
      id: id,
      title: title,
      subtitle: subtitle,
      amountNaira: amountNaira,
      requestedBy: requestedBy,
      approvedCount: approvedCount ?? this.approvedCount,
      requiredCount: requiredCount,
      status: status ?? this.status,
    );
  }
}

final class MonthlyStatementSummary {
  const MonthlyStatementSummary({
    required this.id,
    required this.monthLabel,
    required this.transactionCount,
  });

  final String id;
  final String monthLabel;
  final int transactionCount;
}

final class BusinessSuiteSnapshot {
  const BusinessSuiteSnapshot({
    required this.businessName,
    required this.initials,
    required this.accountNumber,
    required this.bankShortName,
    required this.statusLabel,
    required this.balanceKobo,
    required this.weeklyCollectionsNaira,
    required this.weeklyGrowthLabel,
    required this.weeklyBars,
    required this.recentActivities,
    required this.teamMembers,
    required this.approvalRule,
    required this.bulkBatch,
    required this.approvals,
    required this.monthlyStatements,
  });

  final String businessName;
  final String initials;
  final String accountNumber;
  final String bankShortName;
  final String statusLabel;
  final int balanceKobo;
  final int weeklyCollectionsNaira;
  final String weeklyGrowthLabel;
  final List<WeeklyCollectionBar> weeklyBars;
  final List<BusinessActivityEntry> recentActivities;
  final List<BusinessTeamMember> teamMembers;
  final BusinessApprovalRule approvalRule;
  final BulkTransferBatch bulkBatch;
  final List<BusinessApprovalItem> approvals;
  final List<MonthlyStatementSummary> monthlyStatements;
}

/// Pure-Dart Naira formatter for the Business Suite domain & presentation layers.
abstract final class BusinessNairaFormatter {
  static String formatWhole(int naira) {
    final abs = naira.abs();
    final digits = abs.toString();
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final rem = digits.length - i;
      if (i > 0 && rem % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return '${naira < 0 ? '-' : ''}₦$buf';
  }

  static String formatKobo(int kobo) {
    final abs = kobo.abs();
    final whole = formatWhole(abs ~/ 100);
    final rem = (abs % 100).toString().padLeft(2, '0');
    return '${kobo < 0 ? '-' : ''}$whole.$rem';
  }
}
