import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/banking_models.dart';

/// Remote data source boundary for Core Personal Banking endpoints (`APP-01..15`).
abstract interface class BankingRemoteDataSource {
  Future<BankingDashboardSnapshot> fetchDashboard();

  Future<String> postNipNameEnquiry({
    required String bankName,
    required String accountNumber,
    required bool isCenterPointInternal,
  });

  Future<TransferReceipt> postTransfer({
    required String recipientName,
    required String bankName,
    required String accountNumber,
    required int amountNaira,
    required String narration,
    required String pin,
  });

  Future<BankingTransaction> postAirtimePurchase({
    required String networkName,
    required String phoneNumber,
    required int amountNaira,
  });

  Future<BankingTransaction> postDataPurchase({
    required String networkName,
    required String phoneNumber,
    required DataBundlePlan plan,
  });

  Future<ElectricityMeterInfo> postVerifyMeter({
    required String discoName,
    required bool isPrepaid,
    required String meterNumber,
  });

  Future<BankingTransaction> postPayElectricity({
    required ElectricityMeterInfo meterInfo,
    required int amountNaira,
  });

  Future<bool> postJoinCardWaitlist();
}

/// Frontend-only stub implementation of [BankingRemoteDataSource] seeded with
/// exact Figma `APP-01..15` records.
final class StubBankingRemoteDataSource implements BankingRemoteDataSource {
  StubBankingRemoteDataSource({
    this.simulatedLatency = const Duration(milliseconds: 200),
  });

  final Duration simulatedLatency;

  static const List<BankingTransaction> _seedTransactions = [
    BankingTransaction(
      id: 'tx_1',
      initials: 'CO',
      title: 'Chinedu Emeka Okafor',
      subtitle: 'Transfer · 2:41 PM',
      homeSubtitle: 'GTBank · Today, 2:41 PM',
      dateGroup: 'TODAY',
      amountFormatted: '-₦15,010',
      detailAmountFormatted: '-₦15,010.00',
      type: BankingTransactionType.transferOut,
      status: BankingTransactionStatus.successful,
      recipientName: 'Chinedu Emeka Okafor',
      bankName: 'GTBank',
      accountNumber: '0123456789',
      narration: 'For Saturday groceries',
      feeFormatted: '₦10.00',
      sessionId: '100004261026144112',
      reference: 'CP-2610-8812-4471',
      dateLabel: '26 Oct 2026, 2:41 PM',
    ),
    BankingTransaction(
      id: 'tx_2',
      title: 'MTN Airtime',
      subtitle: '0803 456 7890 · 11:02 AM',
      homeSubtitle: '0803 456 7890 · Today',
      dateGroup: 'TODAY',
      amountFormatted: '-₦1,000',
      detailAmountFormatted: '-₦1,000.00',
      type: BankingTransactionType.airtime,
      status: BankingTransactionStatus.successful,
      recipientName: 'MTN VTU',
      bankName: 'MTN Nigeria',
      accountNumber: '0803 456 7890',
      narration: 'Airtime top-up (2% cashback)',
      feeFormatted: '₦0.00',
      sessionId: '100004261026110205',
      reference: 'CP-2610-8812-4462',
      dateLabel: '26 Oct 2026, 11:02 AM',
    ),
    BankingTransaction(
      id: 'tx_3',
      title: 'Ikeja Electric',
      subtitle: 'Token 3381-…-0921 · 8:15 AM',
      homeSubtitle: 'IKEDC · Today, 8:15 AM',
      dateGroup: 'TODAY',
      amountFormatted: '-₦10,000',
      detailAmountFormatted: '-₦10,000.00',
      type: BankingTransactionType.electricity,
      status: BankingTransactionStatus.successful,
      recipientName: 'Ikeja Electric (IKEDC)',
      bankName: 'IKEDC Prepaid',
      accountNumber: '4521 8890 1234',
      narration: 'Token: 3381-9420-1182-0921',
      feeFormatted: '₦100.00',
      sessionId: '100004261026081544',
      reference: 'CP-2610-8812-4459',
      dateLabel: '26 Oct 2026, 8:15 AM',
    ),
    BankingTransaction(
      id: 'tx_4',
      title: 'Okafor Ventures Ltd',
      subtitle: 'Salary · Zenith Bank',
      homeSubtitle: 'Okafor Ventures Ltd · Yesterday',
      dateGroup: 'YESTERDAY',
      amountFormatted: '+₦150,000',
      detailAmountFormatted: '+₦150,000.00',
      type: BankingTransactionType.transferIn,
      status: BankingTransactionStatus.successful,
      recipientName: 'Adaeze Nwosu',
      bankName: 'Zenith Bank',
      accountNumber: '9012 345 678',
      narration: 'Salary — Zenith Bank',
      feeFormatted: '₦0.00',
      sessionId: '100004251026171022',
      reference: 'CP-2610-8812-4401',
      dateLabel: '25 Oct 2026, 5:10 PM',
    ),
    BankingTransaction(
      id: 'tx_5',
      title: 'Airtel Data 6GB',
      subtitle: '0802 118 4490',
      homeSubtitle: 'Airtel · Yesterday',
      dateGroup: 'YESTERDAY',
      amountFormatted: '-₦2,500',
      detailAmountFormatted: '-₦2,500.00',
      type: BankingTransactionType.data,
      status: BankingTransactionStatus.successful,
      recipientName: 'Airtel Data 6GB',
      bankName: 'Airtel Nigeria',
      accountNumber: '0802 118 4490',
      narration: '6GB Monthly Plan (30 days)',
      feeFormatted: '₦0.00',
      sessionId: '100004251026142001',
      reference: 'CP-2610-8812-4398',
      dateLabel: '25 Oct 2026, 2:20 PM',
    ),
    BankingTransaction(
      id: 'tx_6',
      title: 'Transfer to Opay',
      subtitle: 'Failed · reversed',
      homeSubtitle: 'Opay · Yesterday',
      dateGroup: 'YESTERDAY',
      amountFormatted: '₦0.00',
      detailAmountFormatted: '₦0.00',
      type: BankingTransactionType.transferOut,
      status: BankingTransactionStatus.failedReversed,
      recipientName: 'Opay Recipient',
      bankName: 'Opay',
      accountNumber: '8034567890',
      narration: 'Auto-reversed by NIP',
      feeFormatted: '₦0.00',
      sessionId: '100004251026090814',
      reference: 'CP-2610-8812-4370',
      dateLabel: '25 Oct 2026, 9:08 AM',
    ),
  ];

  static const List<BeneficiaryContact> _seedBeneficiaries = [
    BeneficiaryContact(
      id: 'ben_1',
      initials: 'CO',
      firstName: 'Chinedu',
      fullName: 'CHINEDU EMEKA OKAFOR',
      bankName: 'GTBank (Guaranty Trust)',
      bankShortCode: 'GT',
      accountNumber: '0123456789',
      avatarBgHex: 0xFFFFE3D4,
    ),
    BeneficiaryContact(
      id: 'ben_2',
      initials: 'AE',
      firstName: 'Amaka',
      fullName: 'AMAKA EZE',
      bankName: 'Opay',
      bankShortCode: 'OP',
      accountNumber: '8034567890',
      avatarBgHex: 0xFFE3F6EB,
    ),
    BeneficiaryContact(
      id: 'ben_3',
      initials: 'TB',
      firstName: 'Tunde',
      fullName: 'TUNDE BELLO',
      bankName: 'Access Bank',
      bankShortCode: 'AC',
      accountNumber: '0691234567',
      avatarBgHex: 0xFFE7ECFC,
    ),
    BeneficiaryContact(
      id: 'ben_4',
      initials: 'FB',
      firstName: 'Fatima',
      fullName: 'FATIMA MUSA',
      bankName: 'Zenith Bank',
      bankShortCode: 'ZB',
      accountNumber: '2087654321',
      avatarBgHex: 0xFFFFF4DE,
    ),
  ];

  static const List<AppNotificationItem> _seedNotifications = [
    AppNotificationItem(
      id: 'not_1',
      title: 'You received ₦150,000',
      body: 'Okafor Ventures Ltd sent money via Zenith Bank.',
      timeAgo: '2 min ago',
      category: NotificationCategory.credit,
      isUnread: true,
    ),
    AppNotificationItem(
      id: 'not_2',
      title: 'New device sign-in',
      body: 'iPhone 15 · Lagos. Not you? Lock your account.',
      timeAgo: '1 hr ago',
      category: NotificationCategory.security,
      isUnread: true,
    ),
    AppNotificationItem(
      id: 'not_3',
      title: '₦20 cashback earned',
      body: '2% back on your MTN airtime purchase.',
      timeAgo: 'Today',
      category: NotificationCategory.cashback,
    ),
    AppNotificationItem(
      id: 'not_4',
      title: 'Account fully verified',
      body: 'PND lifted — all features unlocked.',
      timeAgo: 'Yesterday',
      category: NotificationCategory.verification,
    ),
  ];

  @override
  Future<BankingDashboardSnapshot> fetchDashboard() async {
    // TODO(backend-api): GET ${ApiEndpoints.accountProfile} & ${ApiEndpoints.transactions}
    final _ = (ApiEndpoints.accountProfile, ApiEndpoints.transactions);
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return const BankingDashboardSnapshot(
      accountHolderName: 'Adaeze Nwosu',
      initials: 'AN',
      handle: '@adaeze',
      accountNumber: '9012 345 678',
      bankName: '9 Payment Service Bank (9PSB)',
      bankShortName: '9PSB',
      tierLabel: 'Tier 2 · Verified',
      balanceKobo: 18425000, // ₦184,250.00
      savedBeneficiariesCount: 12,
      cardWaitlistJoined: false,
      transactions: _seedTransactions,
      beneficiaries: _seedBeneficiaries,
      notifications: _seedNotifications,
    );
  }

  @override
  Future<String> postNipNameEnquiry({
    required String bankName,
    required String accountNumber,
    required bool isCenterPointInternal,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.nipNameEnquiry}
    final _ = ApiEndpoints.nipNameEnquiry;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    for (final ben in _seedBeneficiaries) {
      if (ben.accountNumber == accountNumber) return ben.fullName;
    }
    return isCenterPointInternal
        ? 'CHINEDU OKAFOR (@chinedu)'
        : 'CHINEDU EMEKA OKAFOR';
  }

  @override
  Future<TransferReceipt> postTransfer({
    required String recipientName,
    required String bankName,
    required String accountNumber,
    required int amountNaira,
    required String narration,
    required String pin,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.executeTransfer}
    final _ = ApiEndpoints.executeTransfer;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final first = recipientName.trim().split(RegExp(r'\s+')).first;
    final cleanFirst = first.isEmpty
        ? 'Recipient'
        : '${first[0].toUpperCase()}${first.substring(1).toLowerCase()}';
    final shortBank = bankName.split(' ').first;
    return TransferReceipt(
      amountNaira: amountNaira,
      feeNaira: 10,
      recipientFirstName: cleanFirst,
      recipientFullName: _titleCase(recipientName),
      bankName: shortBank,
      accountNumber: accountNumber,
      narration: narration.trim().isEmpty ? 'Transfer' : narration.trim(),
      reference: 'CP-2610-8812-4471',
      sessionId: '100004261026144112',
      dateLabel: '26 Oct 2026, 2:41 PM',
    );
  }

  @override
  Future<BankingTransaction> postAirtimePurchase({
    required String networkName,
    required String phoneNumber,
    required int amountNaira,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.buyAirtime}
    final _ = ApiEndpoints.buyAirtime;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return BankingTransaction(
      id: 'tx_air_${DateTime.now().millisecondsSinceEpoch}',
      title: '$networkName Airtime',
      subtitle: '$phoneNumber · Just now',
      homeSubtitle: '$phoneNumber · Today',
      dateGroup: 'TODAY',
      amountFormatted: '-${NairaFormatter.formatWholeNaira(amountNaira)}',
      detailAmountFormatted: '-${NairaFormatter.formatKobo(amountNaira * 100)}',
      type: BankingTransactionType.airtime,
      status: BankingTransactionStatus.successful,
      recipientName: '$networkName VTU',
      bankName: networkName,
      accountNumber: phoneNumber,
      narration: 'Airtime top-up (2% cashback)',
      feeFormatted: '₦0.00',
      sessionId: '100004261026150001',
      reference: 'CP-2610-AIR-9012',
      dateLabel: '26 Oct 2026, Just now',
    );
  }

  @override
  Future<BankingTransaction> postDataPurchase({
    required String networkName,
    required String phoneNumber,
    required DataBundlePlan plan,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.buyData}
    final _ = ApiEndpoints.buyData;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return BankingTransaction(
      id: 'tx_dat_${DateTime.now().millisecondsSinceEpoch}',
      title: '$networkName Data ${plan.sizeLabel}',
      subtitle: '$phoneNumber · Just now',
      homeSubtitle: '$networkName · Today',
      dateGroup: 'TODAY',
      amountFormatted: '-${NairaFormatter.formatWholeNaira(plan.priceNaira)}',
      detailAmountFormatted:
          '-${NairaFormatter.formatKobo(plan.priceNaira * 100)}',
      type: BankingTransactionType.data,
      status: BankingTransactionStatus.successful,
      recipientName: '$networkName ${plan.sizeLabel}',
      bankName: networkName,
      accountNumber: phoneNumber,
      narration: '${plan.sizeLabel} (${plan.validityLabel})',
      feeFormatted: '₦0.00',
      sessionId: '100004261026150112',
      reference: 'CP-2610-DAT-4410',
      dateLabel: '26 Oct 2026, Just now',
    );
  }

  @override
  Future<ElectricityMeterInfo> postVerifyMeter({
    required String discoName,
    required bool isPrepaid,
    required String meterNumber,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.verifyElectricityMeter}
    final _ = ApiEndpoints.verifyElectricityMeter;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return ElectricityMeterInfo(
      discoName: discoName,
      isPrepaid: isPrepaid,
      meterNumber: meterNumber,
      customerName: 'ADAEZE NWOSU',
      customerAddress: '14 Admiralty Way, Lekki Phase 1',
    );
  }

  @override
  Future<BankingTransaction> postPayElectricity({
    required ElectricityMeterInfo meterInfo,
    required int amountNaira,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.payElectricity}
    final _ = ApiEndpoints.payElectricity;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return BankingTransaction(
      id: 'tx_ele_${DateTime.now().millisecondsSinceEpoch}',
      title: meterInfo.discoName.split('(').first.trim(),
      subtitle: 'Token 3381-…-0921 · Just now',
      homeSubtitle: '${meterInfo.discoName} · Today',
      dateGroup: 'TODAY',
      amountFormatted: '-${NairaFormatter.formatWholeNaira(amountNaira)}',
      detailAmountFormatted: '-${NairaFormatter.formatKobo(amountNaira * 100)}',
      type: BankingTransactionType.electricity,
      status: BankingTransactionStatus.successful,
      recipientName: meterInfo.discoName,
      bankName: meterInfo.isPrepaid ? 'Prepaid Meter' : 'Postpaid Meter',
      accountNumber: meterInfo.meterNumber,
      narration: 'Token: 3381-9420-1182-0921',
      feeFormatted: '₦100.00',
      sessionId: '100004261026150588',
      reference: 'CP-2610-ELE-8812',
      dateLabel: '26 Oct 2026, Just now',
    );
  }

  @override
  Future<bool> postJoinCardWaitlist() async {
    // TODO(backend-api): POST ${ApiEndpoints.cardsWaitlist}
    final _ = ApiEndpoints.cardsWaitlist;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return true;
  }

  String _titleCase(String raw) {
    return raw
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }
}
