import 'package:flutter/foundation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../../domain/entities/business_suite_models.dart';
import '../../domain/usecases/business_suite_use_cases.dart';

/// Presentation controller for Phase 4 Business Suite (`BIZ-01..05`).
/// Depends strictly on pure-Dart Domain UseCases and Entities.
class BusinessSuiteController extends ChangeNotifier {
  BusinessSuiteController({
    required this.getBusinessOverviewUseCase,
    required this.inviteTeamMemberUseCase,
    required this.updateApprovalRuleUseCase,
    required this.submitBulkTransferUseCase,
    required this.decideApprovalUseCase,
    required this.generateBusinessStatementUseCase,
    bool prefillDemoInputs = true,
  })  : _businessName = prefillDemoInputs ? 'Okafor Ventures Ltd' : '',
        _initials = prefillDemoInputs ? 'OV' : 'CP',
        _accountNumber = prefillDemoInputs ? '7012 884 106' : '',
        _statusLabel = prefillDemoInputs ? 'Active' : 'Pending',
        _balanceKobo = prefillDemoInputs ? 486230000 : 0,
        _weeklyCollectionsNaira = prefillDemoInputs ? 1284500 : 0,
        _weeklyGrowthLabel = prefillDemoInputs ? '+18%' : '0%';

  final GetBusinessOverviewUseCase getBusinessOverviewUseCase;
  final InviteTeamMemberUseCase inviteTeamMemberUseCase;
  final UpdateApprovalRuleUseCase updateApprovalRuleUseCase;
  final SubmitBulkTransferUseCase submitBulkTransferUseCase;
  final DecideApprovalUseCase decideApprovalUseCase;
  final GenerateBusinessStatementUseCase generateBusinessStatementUseCase;

  bool _hasLoaded = false;
  bool _isLoading = false;
  String? _errorMessage;

  String _businessName;
  String _initials;
  String _accountNumber;
  String _bankShortName = '9PSB';
  String _statusLabel;
  int _balanceKobo;
  int _weeklyCollectionsNaira;
  String _weeklyGrowthLabel;
  List<WeeklyCollectionBar> _weeklyBars = const [];
  List<BusinessActivityEntry> _recentActivities = const [];
  List<BusinessTeamMember> _teamMembers = const [];
  BusinessApprovalRule _approvalRule = const BusinessApprovalRule(
    thresholdNaira: 500000,
    requiredApprovals: 2,
    approverRolesSummary: 'Owner + Approver',
  );
  BulkTransferBatch? _bulkBatch;
  bool _showAllBulkRecipients = false;
  List<BusinessApprovalItem> _approvals = const [];
  BusinessApprovalStatus _selectedApprovalTab = BusinessApprovalStatus.pending;

  String _statementFromDate = '01 Jul 2026';
  String _statementToDate = '26 Oct 2026';
  StatementExportFormat _selectedStatementFormat = StatementExportFormat.pdf;
  List<MonthlyStatementSummary> _monthlyStatements = const [];

  bool get hasLoaded => _hasLoaded;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get businessName => _businessName;
  String get initials => _initials;
  String get accountNumber => _accountNumber;
  String get bankShortName => _bankShortName;
  String get statusLabel => _statusLabel;
  int get balanceKobo => _balanceKobo;
  String get formattedBalance => BusinessNairaFormatter.formatKobo(_balanceKobo);
  int get weeklyCollectionsNaira => _weeklyCollectionsNaira;
  String get formattedWeeklyCollections =>
      BusinessNairaFormatter.formatWhole(_weeklyCollectionsNaira);
  String get weeklyGrowthLabel => _weeklyGrowthLabel;
  List<WeeklyCollectionBar> get weeklyBars => _weeklyBars;
  List<BusinessActivityEntry> get recentActivities => _recentActivities;
  List<BusinessTeamMember> get teamMembers => _teamMembers;
  BusinessApprovalRule get approvalRule => _approvalRule;
  BulkTransferBatch? get bulkBatch => _bulkBatch;
  bool get showAllBulkRecipients => _showAllBulkRecipients;
  List<BusinessApprovalItem> get approvals => _approvals;
  BusinessApprovalStatus get selectedApprovalTab => _selectedApprovalTab;

  int get pendingApprovalsCount => _approvals
      .where((a) => a.status == BusinessApprovalStatus.pending)
      .length;

  List<BusinessApprovalItem> get filteredApprovals => _approvals
      .where((a) => a.status == _selectedApprovalTab)
      .toList(growable: false);

  String get statementFromDate => _statementFromDate;
  String get statementToDate => _statementToDate;
  StatementExportFormat get selectedStatementFormat => _selectedStatementFormat;
  List<MonthlyStatementSummary> get monthlyStatements => _monthlyStatements;

  Future<void> ensureLoaded() async {
    if (_hasLoaded || _isLoading) return;
    await loadOverview();
  }

  Future<void> loadOverview() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getBusinessOverviewUseCase(const NoParams());
    _isLoading = false;

    switch (result) {
      case Success(value: final data):
        _hasLoaded = true;
        _businessName = data.businessName;
        _initials = data.initials;
        _accountNumber = data.accountNumber;
        _bankShortName = data.bankShortName;
        _statusLabel = data.statusLabel;
        _balanceKobo = data.balanceKobo;
        _weeklyCollectionsNaira = data.weeklyCollectionsNaira;
        _weeklyGrowthLabel = data.weeklyGrowthLabel;
        _weeklyBars = data.weeklyBars;
        _recentActivities = data.recentActivities;
        _teamMembers = List<BusinessTeamMember>.from(data.teamMembers);
        _approvalRule = data.approvalRule;
        _bulkBatch = data.bulkBatch;
        _approvals = List<BusinessApprovalItem>.from(data.approvals);
        _monthlyStatements = data.monthlyStatements;
      case Err(:final failure):
        _errorMessage = failure.message;
    }
    notifyListeners();
  }

  Future<bool> inviteTeamMember({
    required String name,
    required String email,
    required BusinessTeamRole role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await inviteTeamMemberUseCase(
      InviteTeamMemberParams(name: name, email: email, role: role),
    );
    _isLoading = false;

    switch (result) {
      case Success(value: final member):
        _teamMembers = [..._teamMembers, member];
        notifyListeners();
        return true;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> updateApprovalRule({
    required int thresholdNaira,
    required int requiredApprovals,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await updateApprovalRuleUseCase(
      UpdateApprovalRuleParams(
        thresholdNaira: thresholdNaira,
        requiredApprovals: requiredApprovals,
      ),
    );
    _isLoading = false;

    switch (result) {
      case Success(value: final rule):
        _approvalRule = rule;
        notifyListeners();
        return true;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  void toggleShowAllBulkRecipients() {
    _showAllBulkRecipients = !_showAllBulkRecipients;
    notifyListeners();
  }

  Future<bool> submitBulkTransfer() async {
    final batch = _bulkBatch;
    if (batch == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await submitBulkTransferUseCase(
      SubmitBulkTransferParams(
        batch: batch,
        availableBalanceKobo: _balanceKobo,
      ),
    );
    _isLoading = false;

    switch (result) {
      case Success(value: final approvalItem):
        _approvals = [approvalItem, ..._approvals];
        _selectedApprovalTab = BusinessApprovalStatus.pending;
        notifyListeners();
        return true;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  void setApprovalTab(BusinessApprovalStatus tab) {
    if (_selectedApprovalTab == tab) return;
    _selectedApprovalTab = tab;
    notifyListeners();
  }

  Future<bool> decideApproval({
    required BusinessApprovalItem item,
    required bool approve,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await decideApprovalUseCase(
      DecideApprovalParams(item: item, approve: approve),
    );
    _isLoading = false;

    switch (result) {
      case Success(value: final updated):
        _approvals = _approvals
            .map((a) => a.id == updated.id ? updated : a)
            .toList(growable: false);
        if (approve) {
          _balanceKobo =
              (_balanceKobo - (updated.amountNaira * 100)).clamp(0, _balanceKobo);
        }
        notifyListeners();
        return true;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  void setStatementDateRange({required String from, required String to}) {
    _statementFromDate = from;
    _statementToDate = to;
    notifyListeners();
  }

  void selectStatementFormat(StatementExportFormat format) {
    if (_selectedStatementFormat == format) return;
    _selectedStatementFormat = format;
    notifyListeners();
  }

  Future<String?> generateStatement() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await generateBusinessStatementUseCase(
      GenerateStatementParams(
        fromDate: _statementFromDate,
        toDate: _statementToDate,
        format: _selectedStatementFormat,
      ),
    );
    _isLoading = false;

    switch (result) {
      case Success(value: final confirmation):
        notifyListeners();
        return confirmation;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return null;
    }
  }
}
