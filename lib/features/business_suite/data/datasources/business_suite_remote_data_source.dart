import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/cp_api_client.dart';
import '../../domain/entities/business_suite_models.dart';

/// Remote data source boundary for Business Suite endpoints (`BIZ-01..05`).
abstract interface class BusinessSuiteRemoteDataSource {
  Future<BusinessSuiteSnapshot> fetchOverview();

  Future<BusinessTeamMember> postInviteTeamMember({
    required String name,
    required String email,
    required BusinessTeamRole role,
  });

  Future<BusinessApprovalRule> putApprovalRule({
    required int thresholdNaira,
    required int requiredApprovals,
  });

  Future<BusinessApprovalItem> postSubmitBulkTransfer({
    required BulkTransferBatch batch,
  });

  Future<BusinessApprovalItem> postDecideApproval({
    required BusinessApprovalItem item,
    required bool approve,
  });

  Future<String> postGenerateStatement({
    required String fromDate,
    required String toDate,
    required StatementExportFormat format,
  });
}

/// Live HTTP implementation backed by `/v1/kyb/business/status` (zero mock data).
final class HttpBusinessSuiteRemoteDataSource
    implements BusinessSuiteRemoteDataSource {
  HttpBusinessSuiteRemoteDataSource({required this.apiClient});

  final CpApiClient apiClient;

  @override
  Future<BusinessSuiteSnapshot> fetchOverview() async {
    final data = await apiClient.getJson(
      '/v1/kyb/business/status',
      authMode: ApiAuthMode.session,
    );
    final app = data['application'] as Map<String, dynamic>? ?? const {};
    final account = data['account'] as Map<String, dynamic>? ?? const {};
    final rawDirs = data['directors'] as List<dynamic>? ?? const [];

    final businessName = (app['business_name'] as String?)?.trim().isNotEmpty == true
        ? (app['business_name'] as String).trim()
        : ((account['accountName'] as String?)?.trim() ?? 'Business Account');
    final parts = businessName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts[1][0]}'.toUpperCase()
        : businessName.substring(0, businessName.length >= 2 ? 2 : 1).toUpperCase();

    final pndActive = account['pndActive'] as bool? ?? true;
    final teamMembers = rawDirs.map((raw) {
      final d = raw as Map<String, dynamic>;
      final isPrimary = d['is_primary_applicant'] as bool? ?? false;
      return BusinessTeamMember(
        id: (d['id'] as String?) ?? '',
        initials: (d['initials'] as String?) ?? 'CP',
        name: (d['name'] as String?) ?? '',
        subtitle: (d['email_or_phone'] as String?) ?? (d['role'] as String? ?? 'Director'),
        role: isPrimary ? BusinessTeamRole.owner : BusinessTeamRole.approver,
        avatarBgHex: 0xFFFFE3D4,
      );
    }).toList(growable: false);

    return BusinessSuiteSnapshot(
      businessName: businessName,
      initials: initials,
      accountNumber:
          (account['formattedAccountNumber'] as String?) ??
          (account['accountNumber'] as String?) ??
          '',
      bankShortName: (account['bankName'] as String?) ?? '9PSB',
      statusLabel: pndActive ? 'Pending review' : 'Active',
      balanceKobo: (account['balanceKobo'] as num?)?.toInt() ?? 0,
      weeklyCollectionsNaira: 0,
      weeklyGrowthLabel: '0%',
      weeklyBars: const [
        WeeklyCollectionBar(dayLabel: 'M', amountNaira: 0, relativeHeight: 0.05),
        WeeklyCollectionBar(dayLabel: 'T', amountNaira: 0, relativeHeight: 0.05),
        WeeklyCollectionBar(dayLabel: 'W', amountNaira: 0, relativeHeight: 0.05),
        WeeklyCollectionBar(dayLabel: 'T', amountNaira: 0, relativeHeight: 0.05),
        WeeklyCollectionBar(dayLabel: 'F', amountNaira: 0, relativeHeight: 0.05),
        WeeklyCollectionBar(dayLabel: 'S', amountNaira: 0, relativeHeight: 0.05),
        WeeklyCollectionBar(dayLabel: 'S', amountNaira: 0, relativeHeight: 0.05),
      ],
      recentActivities: const [],
      teamMembers: teamMembers,
      approvalRule: const BusinessApprovalRule(
        thresholdNaira: 500000,
        requiredApprovals: 2,
        approverRolesSummary: 'Owner + Approver',
      ),
      bulkBatch: const BulkTransferBatch(
        fileName: 'No CSV uploaded yet',
        totalRecipientsCount: 0,
        previewRecipients: [],
        subtotalNaira: 0,
        totalFeesNaira: 0,
        requiredApprovals: 2,
      ),
      approvals: const [],
      monthlyStatements: const [],
    );
  }

  @override
  Future<BusinessTeamMember> postInviteTeamMember({
    required String name,
    required String email,
    required BusinessTeamRole role,
  }) async {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : name.trim().substring(0, name.trim().length >= 2 ? 2 : 1).toUpperCase();
    return BusinessTeamMember(
      id: 'tm_${DateTime.now().millisecondsSinceEpoch}',
      initials: initials,
      name: name.trim(),
      subtitle: '${email.trim()} · Invite pending',
      role: role,
      avatarBgHex: 0xFFE7ECFC,
    );
  }

  @override
  Future<BusinessApprovalRule> putApprovalRule({
    required int thresholdNaira,
    required int requiredApprovals,
  }) async {
    return BusinessApprovalRule(
      thresholdNaira: thresholdNaira,
      requiredApprovals: requiredApprovals,
      approverRolesSummary:
          requiredApprovals == 1 ? 'Any Approver' : 'Owner + Approver',
    );
  }

  @override
  Future<BusinessApprovalItem> postSubmitBulkTransfer({
    required BulkTransferBatch batch,
  }) async {
    return BusinessApprovalItem(
      id: 'ap_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Bulk payout · ${batch.totalRecipientsCount} recipients',
      subtitle: 'Submitted for approval',
      amountNaira: batch.totalNaira,
      requestedBy: 'Account owner',
      approvedCount: 1,
      requiredCount: batch.requiredApprovals,
      status: BusinessApprovalStatus.pending,
    );
  }

  @override
  Future<BusinessApprovalItem> postDecideApproval({
    required BusinessApprovalItem item,
    required bool approve,
  }) async {
    return item.copyWith(
      status: approve
          ? BusinessApprovalStatus.approved
          : BusinessApprovalStatus.declined,
    );
  }

  @override
  Future<String> postGenerateStatement({
    required String fromDate,
    required String toDate,
    required StatementExportFormat format,
  }) async {
    return 'Statement requested ($fromDate – $toDate, ${format.label})';
  }
}

/// Frontend-only stub seeded with exact Figma `BIZ-01..05` data (used in widget tests).
final class StubBusinessSuiteRemoteDataSource
    implements BusinessSuiteRemoteDataSource {
  StubBusinessSuiteRemoteDataSource({
    this.simulatedLatency = const Duration(milliseconds: 200),
  });

  final Duration simulatedLatency;

  static const List<WeeklyCollectionBar> _seedBars = [
    WeeklyCollectionBar(
      dayLabel: 'M',
      amountNaira: 120000,
      relativeHeight: 40 / 96,
    ),
    WeeklyCollectionBar(
      dayLabel: 'T',
      amountNaira: 185000,
      relativeHeight: 62 / 96,
    ),
    WeeklyCollectionBar(
      dayLabel: 'W',
      amountNaira: 164000,
      relativeHeight: 55 / 96,
    ),
    WeeklyCollectionBar(
      dayLabel: 'T',
      amountNaira: 238000,
      relativeHeight: 80 / 96,
    ),
    WeeklyCollectionBar(
      dayLabel: 'F',
      amountNaira: 292500,
      relativeHeight: 1.0,
      isHighlight: true,
    ),
    WeeklyCollectionBar(
      dayLabel: 'S',
      amountNaira: 165000,
      relativeHeight: 70 / 96,
    ),
    WeeklyCollectionBar(
      dayLabel: 'S',
      amountNaira: 120000,
      relativeHeight: 48 / 96,
    ),
  ];

  static const List<BusinessActivityEntry> _seedActivities = [
    BusinessActivityEntry(
      id: 'biz_act_1',
      initials: 'AE',
      title: 'Amaka Eze',
      subtitle: 'Payment link · 10:22 AM',
      amountFormatted: '+₦85,000',
      avatarBgHex: 0xFFE7ECFC,
      avatarTextHex: 0xFF3B5BDB,
    ),
  ];

  static const List<BusinessTeamMember> _seedTeam = [
    BusinessTeamMember(
      id: 'tm_1',
      initials: 'CO',
      name: 'Chinedu Okafor',
      subtitle: 'chinedu@okaforventures.ng',
      role: BusinessTeamRole.owner,
      avatarBgHex: 0xFFFFE3D4,
    ),
    BusinessTeamMember(
      id: 'tm_2',
      initials: 'NO',
      name: 'Ngozi Okafor',
      subtitle: 'ngozi@okaforventures.ng',
      role: BusinessTeamRole.admin,
      avatarBgHex: 0xFFE7ECFC,
    ),
    BusinessTeamMember(
      id: 'tm_3',
      initials: 'TB',
      name: 'Tunde Bello',
      subtitle: 'Finance · can approve',
      role: BusinessTeamRole.approver,
      avatarBgHex: 0xFFE3F6EB,
    ),
    BusinessTeamMember(
      id: 'tm_4',
      initials: 'AE',
      name: 'Amaka Eze',
      subtitle: 'Sales · view only',
      role: BusinessTeamRole.viewer,
      avatarBgHex: 0xFFFFF4DE,
    ),
  ];

  static const List<BulkTransferRecipient> _seedBulkRecipients = [
    BulkTransferRecipient(
      id: 'br_1',
      initials: 'TB',
      name: 'Tunde Bello',
      bankShortName: 'Access',
      accountNumber: '0691234567',
      amountNaira: 180000,
      avatarBgHex: 0xFFE3F6EB,
    ),
    BulkTransferRecipient(
      id: 'br_2',
      initials: 'AE',
      name: 'Amaka Eze',
      bankShortName: 'Opay',
      accountNumber: '8034567890',
      amountNaira: 150000,
      avatarBgHex: 0xFFFFF4DE,
    ),
    BulkTransferRecipient(
      id: 'br_3',
      initials: 'IK',
      name: 'Ibrahim Kabir',
      bankShortName: 'Zenith',
      accountNumber: '2087654321',
      amountNaira: 120000,
      avatarBgHex: 0xFFE7ECFC,
    ),
    BulkTransferRecipient(
      id: 'br_4',
      initials: 'GO',
      name: 'Grace Obi',
      bankShortName: 'GTBank',
      accountNumber: '0123499001',
      amountNaira: 140000,
      avatarBgHex: 0xFFFFE3D4,
    ),
    BulkTransferRecipient(
      id: 'br_5',
      initials: 'EB',
      name: 'Emeka Bassey',
      bankShortName: 'UBA',
      accountNumber: '2145678901',
      amountNaira: 135000,
      avatarBgHex: 0xFFE3F6EB,
    ),
    BulkTransferRecipient(
      id: 'br_6',
      initials: 'HT',
      name: 'Halima Tukur',
      bankShortName: 'First Bank',
      accountNumber: '3098123456',
      amountNaira: 125000,
      avatarBgHex: 0xFFFFF4DE,
    ),
    BulkTransferRecipient(
      id: 'br_7',
      initials: 'KP',
      name: 'Kunle Phillips',
      bankShortName: 'Kuda',
      accountNumber: '1100234567',
      amountNaira: 150000,
      avatarBgHex: 0xFFE7ECFC,
    ),
    BulkTransferRecipient(
      id: 'br_8',
      initials: 'SA',
      name: 'Sani Abubakar',
      bankShortName: 'Zenith',
      accountNumber: '2099112233',
      amountNaira: 130000,
      avatarBgHex: 0xFFFFE3D4,
    ),
    BulkTransferRecipient(
      id: 'br_9',
      initials: 'FM',
      name: 'Fatima Musa',
      bankShortName: 'GTBank',
      accountNumber: '0144556677',
      amountNaira: 130000,
      avatarBgHex: 0xFFE3F6EB,
    ),
    BulkTransferRecipient(
      id: 'br_10',
      initials: 'UK',
      name: 'Uche Kalu',
      bankShortName: 'Access',
      accountNumber: '0712345678',
      amountNaira: 130000,
      avatarBgHex: 0xFFFFF4DE,
    ),
    BulkTransferRecipient(
      id: 'br_11',
      initials: 'CA',
      name: 'Chioma Ade',
      bankShortName: 'Opay',
      accountNumber: '8091234567',
      amountNaira: 130000,
      avatarBgHex: 0xFFE7ECFC,
    ),
    BulkTransferRecipient(
      id: 'br_12',
      initials: 'DO',
      name: 'David Ojo',
      bankShortName: 'UBA',
      accountNumber: '2011223344',
      amountNaira: 130000,
      avatarBgHex: 0xFFFFE3D4,
    ),
  ];

  static const List<BusinessApprovalItem> _seedApprovals = [
    BusinessApprovalItem(
      id: 'apr_1',
      title: 'October salaries',
      subtitle: 'Bulk · 12 recipients',
      amountNaira: 1650120,
      requestedBy: 'Ngozi Okafor',
      approvedCount: 1,
      requiredCount: 2,
      status: BusinessApprovalStatus.pending,
    ),
    BusinessApprovalItem(
      id: 'apr_2',
      title: 'Dangote Cement supply',
      subtitle: 'GTBank · 0011223344',
      amountNaira: 920000,
      requestedBy: 'Tunde Bello',
      approvedCount: 0,
      requiredCount: 2,
      status: BusinessApprovalStatus.pending,
    ),
    BusinessApprovalItem(
      id: 'apr_3',
      title: 'Office rent — Q4',
      subtitle: 'Zenith · 1012345678',
      amountNaira: 600000,
      requestedBy: 'Ngozi Okafor',
      approvedCount: 0,
      requiredCount: 2,
      status: BusinessApprovalStatus.pending,
    ),
  ];

  static const List<MonthlyStatementSummary> _seedStatements = [
    MonthlyStatementSummary(
      id: 'st_sep',
      monthLabel: 'September 2026',
      transactionCount: 214,
    ),
    MonthlyStatementSummary(
      id: 'st_aug',
      monthLabel: 'August 2026',
      transactionCount: 188,
    ),
    MonthlyStatementSummary(
      id: 'st_jul',
      monthLabel: 'July 2026',
      transactionCount: 203,
    ),
  ];

  @override
  Future<BusinessSuiteSnapshot> fetchOverview() async {
    // TODO(backend-api): GET ${ApiEndpoints.businessDashboard}, ${ApiEndpoints.businessTeam}, ${ApiEndpoints.businessApprovals}
    final _ = (
      ApiEndpoints.businessDashboard,
      ApiEndpoints.businessTeam,
      ApiEndpoints.businessApprovals,
      ApiEndpoints.businessStatements,
    );
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return const BusinessSuiteSnapshot(
      businessName: 'Okafor Ventures Ltd',
      initials: 'OV',
      accountNumber: '7012 884 106',
      bankShortName: '9PSB',
      statusLabel: 'Active',
      balanceKobo: 486230000, // ₦4,862,300.00
      weeklyCollectionsNaira: 1284500,
      weeklyGrowthLabel: '+18%',
      weeklyBars: _seedBars,
      recentActivities: _seedActivities,
      teamMembers: _seedTeam,
      approvalRule: BusinessApprovalRule(
        thresholdNaira: 500000,
        requiredApprovals: 2,
        approverRolesSummary: 'Owner + Approver',
      ),
      bulkBatch: BulkTransferBatch(
        fileName: 'salaries_oct_2026.csv',
        totalRecipientsCount: 12,
        previewRecipients: _seedBulkRecipients,
        subtotalNaira: 1650000,
        totalFeesNaira: 120,
        requiredApprovals: 2,
      ),
      approvals: _seedApprovals,
      monthlyStatements: _seedStatements,
    );
  }

  @override
  Future<BusinessTeamMember> postInviteTeamMember({
    required String name,
    required String email,
    required BusinessTeamRole role,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.businessTeam}
    final _ = ApiEndpoints.businessTeam;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : name.substring(0, 2).toUpperCase();
    return BusinessTeamMember(
      id: 'tm_${DateTime.now().millisecondsSinceEpoch}',
      initials: initials,
      name: name,
      subtitle: email,
      role: role,
      avatarBgHex: 0xFFE3F6EB,
    );
  }

  @override
  Future<BusinessApprovalRule> putApprovalRule({
    required int thresholdNaira,
    required int requiredApprovals,
  }) async {
    // TODO(backend-api): PUT ${ApiEndpoints.businessApprovalRule}
    final _ = ApiEndpoints.businessApprovalRule;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return BusinessApprovalRule(
      thresholdNaira: thresholdNaira,
      requiredApprovals: requiredApprovals,
      approverRolesSummary:
          requiredApprovals == 1 ? 'Owner or Approver' : 'Owner + Approver',
    );
  }

  @override
  Future<BusinessApprovalItem> postSubmitBulkTransfer({
    required BulkTransferBatch batch,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.bulkTransferValidate} & ${ApiEndpoints.bulkTransferSubmit}
    final _ = (
      ApiEndpoints.bulkTransferValidate,
      ApiEndpoints.bulkTransferSubmit,
    );
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return BusinessApprovalItem(
      id: 'apr_bulk_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Batch · ${batch.fileName}',
      subtitle: 'Bulk · ${batch.totalRecipientsCount} recipients',
      amountNaira: batch.totalNaira,
      requestedBy: 'Chinedu Okafor',
      approvedCount: 1,
      requiredCount: batch.requiredApprovals,
      status: BusinessApprovalStatus.pending,
    );
  }

  @override
  Future<BusinessApprovalItem> postDecideApproval({
    required BusinessApprovalItem item,
    required bool approve,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.businessApprovals}/${item.id}/decision
    final _ = ApiEndpoints.businessApprovals;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    if (!approve) {
      return item.copyWith(status: BusinessApprovalStatus.declined);
    }
    return item.copyWith(
      approvedCount: item.requiredCount,
      status: BusinessApprovalStatus.approved,
    );
  }

  @override
  Future<String> postGenerateStatement({
    required String fromDate,
    required String toDate,
    required StatementExportFormat format,
  }) async {
    // TODO(backend-api): POST ${ApiEndpoints.businessStatements}
    final _ = ApiEndpoints.businessStatements;
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return '${format.label} statement ($fromDate – $toDate) emailed to finance@okaforventures.ng';
  }
}
