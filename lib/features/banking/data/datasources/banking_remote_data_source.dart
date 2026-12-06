import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/cp_api_client.dart';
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

/// Live HTTP implementation of [BankingRemoteDataSource] backed by `center_point_backend`
/// (`/v1/accounts/me`, `/v1/transfers/*`, `/v1/vas/*`, `/v1/cards/waitlist`).
final class HttpBankingRemoteDataSource implements BankingRemoteDataSource {
  HttpBankingRemoteDataSource({required this.apiClient});

  final CpApiClient apiClient;

  static const List<int> _avatarPalette = [
    0xFFFFE3D4,
    0xFFE3F6EB,
    0xFFE7ECFC,
    0xFFFFF4DE,
  ];

  @override
  Future<BankingDashboardSnapshot> fetchDashboard() async {
    final data = await apiClient.getJson(
      ApiEndpoints.accountProfile,
      authMode: ApiAuthMode.session,
    );

    final rawTxs = (data['transactions'] as List<dynamic>?) ?? const [];
    final rawBens = (data['beneficiaries'] as List<dynamic>?) ?? const [];
    final rawNotes = (data['notifications'] as List<dynamic>?) ?? const [];

    return BankingDashboardSnapshot(
      accountHolderName:
          (data['accountHolderName'] as String?) ?? 'Center Point User',
      initials: (data['initials'] as String?) ?? 'CP',
      handle: (data['handle'] as String?) ?? '@user',
      accountNumber: (data['accountNumber'] as String?) ?? 'Pending',
      bankName: (data['bankName'] as String?) ?? '9 Payment Service Bank (9PSB)',
      bankShortName: (data['bankShortName'] as String?) ?? '9PSB',
      tierLabel: (data['tierLabel'] as String?) ?? 'Tier 1 · Verified',
      balanceKobo: (data['balanceKobo'] as num?)?.toInt() ?? 0,
      savedBeneficiariesCount:
          (data['savedBeneficiariesCount'] as num?)?.toInt() ?? rawBens.length,
      cardWaitlistJoined: (data['cardWaitlistJoined'] as bool?) ?? false,
      transactions: rawTxs
          .whereType<Map<String, dynamic>>()
          .map(_mapTransaction)
          .toList(growable: false),
      beneficiaries: rawBens
          .whereType<Map<String, dynamic>>()
          .toList()
          .asMap()
          .entries
          .map((e) => _mapBeneficiary(e.value, e.key))
          .toList(growable: false),
      notifications: rawNotes
          .whereType<Map<String, dynamic>>()
          .map(_mapNotification)
          .toList(growable: false),
    );
  }

  @override
  Future<String> postNipNameEnquiry({
    required String bankName,
    required String accountNumber,
    required bool isCenterPointInternal,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.nipNameEnquiry,
      authMode: ApiAuthMode.session,
      body: {
        if (isCenterPointInternal) 'bankCode': '120001',
        'bankName': isCenterPointInternal
            ? '9 Payment Service Bank (9PSB)'
            : bankName,
        'accountNumber': accountNumber,
      },
    );
    return (data['accountName'] as String?) ?? 'VERIFIED RECIPIENT';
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
    final isInternal = bankName.toLowerCase().contains('9psb') ||
        bankName.toLowerCase().contains('center point');
    final data = await apiClient.postJson(
      ApiEndpoints.executeTransfer,
      authMode: ApiAuthMode.session,
      body: {
        if (isInternal) 'bankCode': '120001',
        'bankName': bankName,
        'accountNumber': accountNumber,
        'amountNaira': amountNaira,
        'narration': narration,
        'pin': pin,
      },
    );

    final receipt = (data['receipt'] as Map<String, dynamic>?) ?? data;
    final fullName = (receipt['recipientName'] as String?) ?? recipientName;
    final first = fullName.trim().split(RegExp(r'\s+')).first;
    final cleanFirst = first.isEmpty
        ? 'Recipient'
        : '${first[0].toUpperCase()}${first.substring(1).toLowerCase()}';
    final amountKobo = (receipt['amountKobo'] as num?)?.toInt();
    final feeKobo = (receipt['feeKobo'] as num?)?.toInt();
    final createdAt = (receipt['createdAt'] as String?) ?? '';

    return TransferReceipt(
      amountNaira: amountKobo != null ? (amountKobo ~/ 100) : amountNaira,
      feeNaira: feeKobo != null ? (feeKobo ~/ 100) : (isInternal ? 0 : 10),
      recipientFirstName: cleanFirst,
      recipientFullName: _titleCase(fullName),
      bankName: (receipt['bankName'] as String?) ?? bankName,
      accountNumber: (receipt['accountNumber'] as String?) ?? accountNumber,
      narration: (receipt['narration'] as String?) ??
          (narration.trim().isEmpty ? 'Transfer' : narration.trim()),
      reference: (receipt['reference'] as String?) ?? '',
      sessionId: (receipt['sessionId'] as String?) ?? '',
      dateLabel: _formatDateLabel(createdAt),
    );
  }

  @override
  Future<BankingTransaction> postAirtimePurchase({
    required String networkName,
    required String phoneNumber,
    required int amountNaira,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.buyAirtime,
      authMode: ApiAuthMode.session,
      body: {
        'network': networkName.toUpperCase(),
        'phoneNumber': phoneNumber,
        'amountNaira': amountNaira,
      },
    );
    final tx = (data['transaction'] as Map<String, dynamic>?) ?? data;
    return _mapTransaction(tx);
  }

  @override
  Future<BankingTransaction> postDataPurchase({
    required String networkName,
    required String phoneNumber,
    required DataBundlePlan plan,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.buyData,
      authMode: ApiAuthMode.session,
      body: {
        'network': networkName.toUpperCase(),
        'phoneNumber': phoneNumber,
        'productId': plan.id,
        'sizeLabel': plan.sizeLabel,
      },
    );
    final tx = (data['transaction'] as Map<String, dynamic>?) ?? data;
    return _mapTransaction(tx);
  }

  @override
  Future<ElectricityMeterInfo> postVerifyMeter({
    required String discoName,
    required bool isPrepaid,
    required String meterNumber,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.verifyElectricityMeter,
      authMode: ApiAuthMode.session,
      body: {
        'discoName': discoName,
        'isPrepaid': isPrepaid,
        'meterNumber': meterNumber,
      },
    );
    return ElectricityMeterInfo(
      discoName: (data['discoName'] as String?) ?? discoName,
      isPrepaid: (data['isPrepaid'] as bool?) ?? isPrepaid,
      meterNumber: (data['meterNumber'] as String?) ?? meterNumber,
      customerName: (data['customerName'] as String?) ?? 'VERIFIED CUSTOMER',
      customerAddress:
          (data['customerAddress'] as String?) ?? 'Verified via 9PSB VAS',
      otherField: data['otherField'] as String?,
    );
  }

  @override
  Future<BankingTransaction> postPayElectricity({
    required ElectricityMeterInfo meterInfo,
    required int amountNaira,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.payElectricity,
      authMode: ApiAuthMode.session,
      body: {
        'discoName': meterInfo.discoName,
        'isPrepaid': meterInfo.isPrepaid,
        'meterNumber': meterInfo.meterNumber,
        'customerName': meterInfo.customerName,
        if (meterInfo.otherField != null && meterInfo.otherField!.isNotEmpty)
          'otherField': meterInfo.otherField,
        'amountNaira': amountNaira,
      },
    );
    final tx = (data['transaction'] as Map<String, dynamic>?) ?? data;
    return _mapTransaction(tx);
  }

  @override
  Future<bool> postJoinCardWaitlist() async {
    final data = await apiClient.postJson(
      ApiEndpoints.cardsWaitlist,
      authMode: ApiAuthMode.session,
      body: const {},
    );
    return (data['joined'] as bool?) ?? true;
  }

  BankingTransaction _mapTransaction(Map<String, dynamic> j) {
    final rawType = (j['type'] as String?) ?? 'transfer_out';
    final type = switch (rawType) {
      'transfer_in' || 'reversal' => BankingTransactionType.transferIn,
      'airtime' => BankingTransactionType.airtime,
      'data' => BankingTransactionType.data,
      'electricity' => BankingTransactionType.electricity,
      _ => BankingTransactionType.transferOut,
    };

    final rawStatus = (j['status'] as String?) ?? 'successful';
    final status = switch (rawStatus) {
      'pending' => BankingTransactionStatus.pending,
      'failed' || 'reversed' => BankingTransactionStatus.failedReversed,
      _ => BankingTransactionStatus.successful,
    };

    final isCredit =
        (j['direction'] as String?) == 'credit' ||
        type == BankingTransactionType.transferIn;
    final totalKobo = (j['totalKobo'] as num?)?.toInt() ??
        (j['amountKobo'] as num?)?.toInt() ??
        0;
    final feeKobo = (j['feeKobo'] as num?)?.toInt() ?? 0;
    final sign = isCredit ? '+' : '-';
    final amountFormatted = status == BankingTransactionStatus.failedReversed
        ? '₦0.00'
        : '$sign${NairaFormatter.formatWholeNaira(totalKobo ~/ 100)}';
    final detailAmountFormatted =
        status == BankingTransactionStatus.failedReversed
            ? '₦0.00'
            : '$sign${NairaFormatter.formatKobo(totalKobo)}';

    final counterpartyName =
        (j['counterpartyName'] as String?) ?? 'Transaction';
    final counterpartyBank = (j['counterpartyBank'] as String?) ?? '9PSB';
    final counterpartyAccount = (j['counterpartyAccount'] as String?) ?? '';
    final tokenCode = j['tokenCode'] as String?;
    final narration = tokenCode != null && tokenCode.isNotEmpty
        ? 'Token: $tokenCode'
        : ((j['narration'] as String?) ?? '');
    final createdAt = (j['createdAt'] as String?) ?? '';
    final dateGroup = _dateGroupFor(createdAt);
    final timeShort = _formatTimeShort(createdAt);

    final subtitle = switch (type) {
      BankingTransactionType.electricity when tokenCode != null =>
        'Token ${tokenCode.length > 10 ? '${tokenCode.substring(0, 4)}-…-${tokenCode.substring(tokenCode.length - 4)}' : tokenCode} · $timeShort',
      BankingTransactionType.transferIn => '$counterpartyBank · $timeShort',
      _ => '$counterpartyBank · $timeShort',
    };

    return BankingTransaction(
      id: (j['id'] as String?) ?? (j['reference'] as String?) ?? '',
      initials: _initialsOf(counterpartyName),
      title: _titleCase(counterpartyName),
      subtitle: subtitle,
      homeSubtitle: '$counterpartyBank · $dateGroup',
      dateGroup: dateGroup,
      amountFormatted: amountFormatted,
      detailAmountFormatted: detailAmountFormatted,
      type: type,
      status: status,
      recipientName: _titleCase(counterpartyName),
      bankName: counterpartyBank,
      accountNumber: counterpartyAccount,
      narration: narration,
      feeFormatted: NairaFormatter.formatKobo(feeKobo),
      sessionId: (j['sessionId'] as String?) ?? (j['reference'] as String?) ?? '',
      reference: (j['reference'] as String?) ?? '',
      dateLabel: _formatDateLabel(createdAt),
    );
  }

  BeneficiaryContact _mapBeneficiary(Map<String, dynamic> j, int index) {
    final fullName = (j['accountName'] as String?) ?? 'Recipient';
    final bankName = (j['bankName'] as String?) ?? 'Bank';
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final firstName = parts.isEmpty ? 'Recipient' : _titleCase(parts.first);
    return BeneficiaryContact(
      id: (j['id'] as String?) ?? 'ben_$index',
      initials: _initialsOf(fullName),
      firstName: firstName,
      fullName: fullName.toUpperCase(),
      bankName: bankName,
      bankShortCode: _initialsOf(bankName),
      accountNumber: (j['accountNumber'] as String?) ?? '',
      avatarBgHex: _avatarPalette[index % _avatarPalette.length],
    );
  }

  AppNotificationItem _mapNotification(Map<String, dynamic> j) {
    final cat = switch ((j['category'] as String?) ?? 'credit') {
      'security' => NotificationCategory.security,
      'cashback' => NotificationCategory.cashback,
      'verification' => NotificationCategory.verification,
      _ => NotificationCategory.credit,
    };
    return AppNotificationItem(
      id: (j['id'] as String?) ?? '',
      title: (j['title'] as String?) ?? '',
      body: (j['body'] as String?) ?? '',
      timeAgo: _timeAgo((j['createdAt'] as String?) ?? ''),
      category: cat,
      isUnread: (j['isUnread'] as bool?) ?? false,
    );
  }

  String _initialsOf(String text) {
    final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return 'CP';
    if (words.length == 1) {
      return words.first.substring(0, words.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  String _titleCase(String raw) {
    return raw
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _dateGroupFor(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return 'RECENT';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    return '${dt.day} ${_monthName(dt.month).toUpperCase()}';
  }

  String _formatTimeShort(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return 'Just now';
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$mm $suffix';
  }

  String _formatDateLabel(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return 'Just now';
    return '${dt.day} ${_monthName(dt.month)} ${dt.year}, ${_formatTimeShort(iso)}';
  }

  String _timeAgo(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return 'Just now';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays} days ago';
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[(month - 1).clamp(0, 11)];
  }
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
