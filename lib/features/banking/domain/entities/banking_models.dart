/// Pure-Dart Naira currency formatting helper for Domain & Presentation layers.
abstract final class NairaFormatter {
  static String formatWholeNaira(int naira) {
    final abs = naira.abs();
    final digits = abs.toString();
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return '${naira < 0 ? '-' : ''}₦$buf';
  }

  static String formatKobo(int kobo, {bool showSign = false}) {
    final abs = kobo.abs();
    final naira = abs ~/ 100;
    final remKobo = (abs % 100).toString().padLeft(2, '0');
    final whole = formatWholeNaira(naira);
    final sign = kobo < 0 ? '-' : (showSign && kobo > 0 ? '+' : '');
    return '$sign$whole.$remKobo';
  }
}

/// Nigerian commercial/microfinance bank entry (`APP-02`).
final class BankInfo {
  const BankInfo({
    required this.code,
    required this.shortCode,
    required this.name,
    required this.badgeColorHex,
  });

  final String code;
  final String shortCode;
  final String name;
  final int badgeColorHex;
}

/// Saved or recent transfer beneficiary (`APP-02`).
final class BeneficiaryContact {
  const BeneficiaryContact({
    required this.id,
    required this.initials,
    required this.firstName,
    required this.fullName,
    required this.bankName,
    required this.bankShortCode,
    required this.accountNumber,
    required this.avatarBgHex,
  });

  final String id;
  final String initials;
  final String firstName;
  final String fullName;
  final String bankName;
  final String bankShortCode;
  final String accountNumber;
  final int avatarBgHex;
}

/// Completed transfer receipt (`APP-05`).
final class TransferReceipt {
  const TransferReceipt({
    required this.amountNaira,
    required this.feeNaira,
    required this.recipientFirstName,
    required this.recipientFullName,
    required this.bankName,
    required this.accountNumber,
    required this.narration,
    required this.reference,
    required this.sessionId,
    required this.dateLabel,
  });

  final int amountNaira;
  final int feeNaira;
  final String recipientFirstName;
  final String recipientFullName;
  final String bankName;
  final String accountNumber;
  final String narration;
  final String reference;
  final String sessionId;
  final String dateLabel;

  int get totalNaira => amountNaira + feeNaira;
}

/// Mobile network operator for Airtime/Data (`APP-06` & `APP-07`).
final class TelecomNetwork {
  const TelecomNetwork({
    required this.id,
    required this.shortCode,
    required this.name,
    required this.colorHex,
    this.darkText = false,
  });

  final String id;
  final String shortCode;
  final String name;
  final int colorHex;
  final bool darkText;
}

/// Data bundle plan item (`APP-07`).
final class DataBundlePlan {
  const DataBundlePlan({
    required this.id,
    required this.category,
    required this.sizeLabel,
    required this.validityLabel,
    required this.priceNaira,
  });

  final String id;
  final String category;
  final String sizeLabel;
  final String validityLabel;
  final int priceNaira;
}

/// Verified electricity meter lookup result (`APP-08`).
final class ElectricityMeterInfo {
  const ElectricityMeterInfo({
    required this.discoName,
    required this.isPrepaid,
    required this.meterNumber,
    required this.customerName,
    required this.customerAddress,
    this.otherField,
  });

  final String discoName;
  final bool isPrepaid;
  final String meterNumber;
  final String customerName;
  final String customerAddress;
  final String? otherField;
}

enum BankingTransactionType {
  transferOut,
  transferIn,
  airtime,
  data,
  electricity,
}

enum BankingTransactionStatus {
  successful,
  pending,
  failedReversed,
}

/// Unified transaction item for `APP-01`, `APP-09`, and `APP-10`.
final class BankingTransaction {
  const BankingTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.homeSubtitle,
    required this.dateGroup,
    required this.amountFormatted,
    required this.detailAmountFormatted,
    required this.type,
    required this.status,
    required this.recipientName,
    required this.bankName,
    required this.accountNumber,
    required this.narration,
    required this.feeFormatted,
    required this.sessionId,
    required this.reference,
    required this.dateLabel,
    this.initials,
  });

  final String id;
  final String title;
  final String subtitle;
  final String homeSubtitle;
  final String dateGroup;
  final String amountFormatted;
  final String detailAmountFormatted;
  final BankingTransactionType type;
  final BankingTransactionStatus status;
  final String recipientName;
  final String bankName;
  final String accountNumber;
  final String narration;
  final String feeFormatted;
  final String sessionId;
  final String reference;
  final String dateLabel;
  final String? initials;

  bool get isCredit => type == BankingTransactionType.transferIn;
  bool get isBill =>
      type == BankingTransactionType.airtime ||
      type == BankingTransactionType.data ||
      type == BankingTransactionType.electricity;
}

enum NotificationCategory {
  credit,
  security,
  cashback,
  verification,
}

/// Categorized push/in-app notification (`APP-15`).
final class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.category,
    this.isUnread = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final NotificationCategory category;
  final bool isUnread;
}

/// Initial personal banking overview (`APP-01` & `APP-14`).
final class BankingDashboardSnapshot {
  const BankingDashboardSnapshot({
    required this.accountHolderName,
    required this.initials,
    required this.handle,
    required this.accountNumber,
    required this.bankName,
    required this.bankShortName,
    required this.tierLabel,
    required this.balanceKobo,
    required this.savedBeneficiariesCount,
    required this.cardWaitlistJoined,
    required this.transactions,
    required this.beneficiaries,
    required this.notifications,
  });

  final String accountHolderName;
  final String initials;
  final String handle;
  final String accountNumber;
  final String bankName;
  final String bankShortName;
  final String tierLabel;
  final int balanceKobo;
  final int savedBeneficiariesCount;
  final bool cardWaitlistJoined;
  final List<BankingTransaction> transactions;
  final List<BeneficiaryContact> beneficiaries;
  final List<AppNotificationItem> notifications;
}
