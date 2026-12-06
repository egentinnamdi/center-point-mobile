import 'package:flutter/foundation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../../domain/entities/banking_catalog.dart';
import '../../domain/entities/banking_models.dart';
import '../../domain/usecases/banking_use_cases.dart';

enum TransactionHistoryFilter {
  all('All'),
  moneyIn('Money in'),
  moneyOut('Money out'),
  bills('Bills');

  const TransactionHistoryFilter(this.label);
  final String label;
}

/// Presentation state controller for Core Personal Banking (`APP-01..15`).
/// Depends strictly on Domain UseCases & Entities (zero `/data/` imports).
class BankingController extends ChangeNotifier {
  BankingController({
    required this.getBankingDashboardUseCase,
    required this.resolveNipRecipientUseCase,
    required this.executeTransferUseCase,
    required this.purchaseAirtimeUseCase,
    required this.purchaseDataBundleUseCase,
    required this.verifyElectricityMeterUseCase,
    required this.payElectricityUseCase,
    required this.joinCardWaitlistUseCase,
    bool prefillDemoInputs = true,
  })  : _accountHolderName = prefillDemoInputs ? 'Adaeze Nwosu' : '',
        _initials = prefillDemoInputs ? 'AN' : 'CP',
        _handle = prefillDemoInputs ? '@adaeze' : '',
        _accountNumber = prefillDemoInputs ? '9012 345 678' : '',
        _tierLabel =
            prefillDemoInputs ? 'Tier 2 · Verified' : 'Tier 1 · Verified',
        _balanceKobo = prefillDemoInputs ? 18425000 : 0,
        _savedBeneficiariesCount = prefillDemoInputs ? 12 : 0,
        _recipientAccountNumber = prefillDemoInputs ? '0123456789' : '',
        _resolvedRecipientName =
            prefillDemoInputs ? 'CHINEDU EMEKA OKAFOR' : null,
        _transferAmountDigits = prefillDemoInputs ? '15000' : '',
        _transferNarration =
            prefillDemoInputs ? 'For Saturday groceries' : '',
        _airtimePhone = prefillDemoInputs ? '0803 456 7890' : '',
        _dataPhone = prefillDemoInputs ? '0802 118 4490' : '',
        _meterNumber = prefillDemoInputs ? '4521 8890 1234' : '',
        _verifiedMeter = prefillDemoInputs
            ? const ElectricityMeterInfo(
                discoName: 'Ikeja Electric (IKEDC)',
                isPrepaid: true,
                meterNumber: '4521 8890 1234',
                customerName: 'ADAEZE NWOSU',
                customerAddress: '14 Admiralty Way, Lekki Phase 1',
              )
            : null;

  final GetBankingDashboardUseCase getBankingDashboardUseCase;
  final ResolveNipRecipientUseCase resolveNipRecipientUseCase;
  final ExecuteTransferUseCase executeTransferUseCase;
  final PurchaseAirtimeUseCase purchaseAirtimeUseCase;
  final PurchaseDataBundleUseCase purchaseDataBundleUseCase;
  final VerifyElectricityMeterUseCase verifyElectricityMeterUseCase;
  final PayElectricityUseCase payElectricityUseCase;
  final JoinCardWaitlistUseCase joinCardWaitlistUseCase;

  // Overview / profile state
  bool _hasLoaded = false;
  bool _isLoading = false;
  String? _errorMessage;

  String _accountHolderName;
  String _initials;
  String _handle;
  String _accountNumber;
  String _bankName = '9 Payment Service Bank (9PSB)';
  String _bankShortName = '9PSB';
  String _tierLabel;
  int _balanceKobo;
  bool _hideBalance = false;
  int _savedBeneficiariesCount;
  bool _cardWaitlistJoined = false;
  bool _faceIdEnabled = true;

  List<BankingTransaction> _transactions = const [];
  List<BeneficiaryContact> _beneficiaries = const [];
  List<AppNotificationItem> _notifications = const [];

  // Transfer draft (`APP-02..05`)
  bool _isCenterPointInternal = false;
  BankInfo _selectedBank = BankingCatalog.nigerianBanks.first;
  String _recipientAccountNumber;
  String? _resolvedRecipientName;
  bool _isResolvingRecipient = false;
  String _transferAmountDigits;
  String _transferNarration;
  bool _saveAsBeneficiary = true;
  TransferReceipt? _lastTransferReceipt;

  // Airtime (`APP-06`)
  TelecomNetwork _airtimeNetwork = BankingCatalog.telecomNetworks.first;
  String _airtimePhone;
  int _airtimeAmount = 1000;

  // Data (`APP-07`)
  TelecomNetwork _dataNetwork = BankingCatalog.telecomNetworks[1]; // Airtel
  String _dataPhone;
  String _dataCategory = 'Monthly';
  DataBundlePlan _selectedDataPlan = BankingCatalog.dataPlans.firstWhere(
    (p) => p.id == 'm_6gb',
  );

  // Electricity (`APP-08`)
  String _selectedDisco = BankingCatalog.electricityDiscos.first;
  bool _isPrepaidMeter = true;
  String _meterNumber;
  ElectricityMeterInfo? _verifiedMeter;
  bool _isVerifyingMeter = false;
  int _electricityAmount = 10000;

  // History (`APP-09` & `APP-10`)
  String _historySearchQuery = '';
  TransactionHistoryFilter _historyFilter = TransactionHistoryFilter.all;
  BankingTransaction? _selectedTransaction;

  // Getters
  bool get hasLoaded => _hasLoaded;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get accountHolderName => _accountHolderName;
  String get initials => _initials;
  String get handle => _handle;
  String get accountNumber => _accountNumber;
  String get bankName => _bankName;
  String get bankShortName => _bankShortName;
  String get tierLabel => _tierLabel;
  int get balanceKobo => _balanceKobo;
  bool get hideBalance => _hideBalance;
  String get formattedBalance => _hideBalance
      ? '₦••••••••'
      : NairaFormatter.formatKobo(_balanceKobo);
  String get unmaskedFormattedBalance => NairaFormatter.formatKobo(_balanceKobo);
  int get savedBeneficiariesCount => _savedBeneficiariesCount;
  bool get cardWaitlistJoined => _cardWaitlistJoined;
  bool get faceIdEnabled => _faceIdEnabled;

  List<BankingTransaction> get transactions => _transactions;
  List<BankingTransaction> get recentHomeTransactions =>
      _transactions.take(3).toList(growable: false);
  List<BeneficiaryContact> get beneficiaries => _beneficiaries;
  List<AppNotificationItem> get notifications => _notifications;
  int get unreadNotificationCount =>
      _notifications.where((n) => n.isUnread).length;

  // Transfer getters
  bool get isCenterPointInternal => _isCenterPointInternal;
  BankInfo get selectedBank => _selectedBank;
  String get recipientAccountNumber => _recipientAccountNumber;
  String? get resolvedRecipientName => _resolvedRecipientName;
  bool get isResolvingRecipient => _isResolvingRecipient;
  String get transferAmountDigits => _transferAmountDigits;
  int get transferAmountNaira => int.tryParse(_transferAmountDigits) ?? 0;
  int get transferFeeNaira => ExecuteTransferUseCase.standardNipFeeNaira;
  int get transferTotalNaira => transferAmountNaira + transferFeeNaira;
  String get transferNarration => _transferNarration;
  bool get saveAsBeneficiary => _saveAsBeneficiary;
  TransferReceipt? get lastTransferReceipt => _lastTransferReceipt;

  String get recipientDisplayName {
    final raw = _resolvedRecipientName;
    if (raw == null || raw.trim().isEmpty) return 'Recipient';
    return raw
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  String get recipientInitials {
    final parts = recipientDisplayName
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CP';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get recipientShortBankName => _isCenterPointInternal
      ? 'Center Point'
      : _selectedBank.name.split(' ').first;

  bool get canProceedToAmount =>
      _recipientAccountNumber.replaceAll(RegExp(r'\D'), '').length == 10 &&
      _resolvedRecipientName != null &&
      !_isResolvingRecipient;

  bool get canConfirmTransfer => transferAmountNaira >= 100;

  // Airtime getters
  TelecomNetwork get airtimeNetwork => _airtimeNetwork;
  String get airtimePhone => _airtimePhone;
  int get airtimeAmount => _airtimeAmount;

  // Data getters
  TelecomNetwork get dataNetwork => _dataNetwork;
  String get dataPhone => _dataPhone;
  String get dataCategory => _dataCategory;
  DataBundlePlan get selectedDataPlan => _selectedDataPlan;
  List<DataBundlePlan> get filteredDataPlans => BankingCatalog.dataPlans
      .where((p) => p.category == _dataCategory)
      .toList(growable: false);

  // Electricity getters
  String get selectedDisco => _selectedDisco;
  bool get isPrepaidMeter => _isPrepaidMeter;
  String get meterNumber => _meterNumber;
  ElectricityMeterInfo? get verifiedMeter => _verifiedMeter;
  bool get isVerifyingMeter => _isVerifyingMeter;
  int get electricityAmount => _electricityAmount;

  // History getters
  String get historySearchQuery => _historySearchQuery;
  TransactionHistoryFilter get historyFilter => _historyFilter;
  BankingTransaction? get selectedTransaction =>
      _selectedTransaction ??
      (_transactions.isNotEmpty ? _transactions.first : null);

  List<BankingTransaction> get filteredTransactions {
    final q = _historySearchQuery.trim().toLowerCase();
    return _transactions.where((tx) {
      final matchesFilter = switch (_historyFilter) {
        TransactionHistoryFilter.all => true,
        TransactionHistoryFilter.moneyIn => tx.isCredit,
        TransactionHistoryFilter.moneyOut => !tx.isCredit && !tx.isBill,
        TransactionHistoryFilter.bills => tx.isBill,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return tx.title.toLowerCase().contains(q) ||
          tx.bankName.toLowerCase().contains(q) ||
          tx.reference.toLowerCase().contains(q) ||
          tx.subtitle.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  Future<void> ensureLoaded() async {
    if (_hasLoaded || _isLoading) return;
    await loadDashboard();
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getBankingDashboardUseCase(const NoParams());
    _isLoading = false;

    switch (result) {
      case Success(value: final data):
        _hasLoaded = true;
        _accountHolderName = data.accountHolderName;
        _initials = data.initials;
        _handle = data.handle;
        _accountNumber = data.accountNumber;
        _bankName = data.bankName;
        _bankShortName = data.bankShortName;
        _tierLabel = data.tierLabel;
        _balanceKobo = data.balanceKobo;
        _savedBeneficiariesCount = data.savedBeneficiariesCount;
        _cardWaitlistJoined = data.cardWaitlistJoined;
        _transactions = List<BankingTransaction>.from(data.transactions);
        _beneficiaries = List<BeneficiaryContact>.from(data.beneficiaries);
        _notifications = List<AppNotificationItem>.from(data.notifications);
        if (_transactions.isNotEmpty && _selectedTransaction == null) {
          _selectedTransaction = _transactions.first;
        }
      case Err(:final failure):
        _errorMessage = failure.message;
    }
    notifyListeners();
  }

  void toggleHideBalance() {
    _hideBalance = !_hideBalance;
    notifyListeners();
  }

  void toggleFaceId(bool value) {
    _faceIdEnabled = value;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  // --- Transfer Flow (`APP-02..05`) ---

  void setTransferMode({required bool isCenterPointInternal}) {
    if (_isCenterPointInternal == isCenterPointInternal) return;
    _isCenterPointInternal = isCenterPointInternal;
    _errorMessage = null;
    notifyListeners();
    if (_recipientAccountNumber.replaceAll(RegExp(r'\D'), '').length == 10) {
      resolveRecipientName();
    }
  }

  void selectBank(BankInfo bank) {
    _selectedBank = bank;
    _errorMessage = null;
    notifyListeners();
    if (_recipientAccountNumber.replaceAll(RegExp(r'\D'), '').length == 10) {
      resolveRecipientName();
    }
  }

  void selectBeneficiary(BeneficiaryContact contact) {
    _isCenterPointInternal = false;
    final matchingBank = BankingCatalog.nigerianBanks.where(
      (b) => b.name == contact.bankName || b.shortCode == contact.bankShortCode,
    );
    if (matchingBank.isNotEmpty) {
      _selectedBank = matchingBank.first;
    }
    _recipientAccountNumber = contact.accountNumber;
    _resolvedRecipientName = contact.fullName;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> updateRecipientAccountNumber(String value) async {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final clipped = digits.length > 10 ? digits.substring(0, 10) : digits;
    _recipientAccountNumber = clipped;
    _errorMessage = null;
    if (clipped.length < 10) {
      _resolvedRecipientName = null;
      _isResolvingRecipient = false;
      notifyListeners();
      return;
    }
    await resolveRecipientName();
  }

  Future<void> resolveRecipientName() async {
    _isResolvingRecipient = true;
    _errorMessage = null;
    notifyListeners();

    final result = await resolveNipRecipientUseCase(
      ResolveRecipientParams(
        bankName: _isCenterPointInternal ? 'Center Point' : _selectedBank.name,
        accountNumber: _recipientAccountNumber,
        isCenterPointInternal: _isCenterPointInternal,
      ),
    );
    _isResolvingRecipient = false;

    switch (result) {
      case Success(value: final data):
        _resolvedRecipientName = data;
      case Err(:final failure):
        _resolvedRecipientName = null;
        _errorMessage = failure.message;
    }
    notifyListeners();
  }

  void appendTransferAmountDigit(String digit) {
    if (_transferAmountDigits == '0') {
      _transferAmountDigits = digit;
    } else if (_transferAmountDigits.length < 8) {
      _transferAmountDigits += digit;
    }
    _errorMessage = null;
    notifyListeners();
  }

  void backspaceTransferAmount() {
    if (_transferAmountDigits.isNotEmpty) {
      _transferAmountDigits = _transferAmountDigits.substring(
        0,
        _transferAmountDigits.length - 1,
      );
      _errorMessage = null;
      notifyListeners();
    }
  }

  void setTransferPresetAmount(int amountNaira) {
    _transferAmountDigits = amountNaira.toString();
    _errorMessage = null;
    notifyListeners();
  }

  void updateTransferNarration(String value) {
    _transferNarration = value;
  }

  void toggleSaveBeneficiary(bool value) {
    _saveAsBeneficiary = value;
    notifyListeners();
  }

  Future<bool> submitTransfer(String pin) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await executeTransferUseCase(
      ExecuteTransferParams(
        recipientName: _resolvedRecipientName ?? '',
        bankName: _isCenterPointInternal ? 'Center Point' : _selectedBank.name,
        accountNumber: _recipientAccountNumber,
        amountNaira: transferAmountNaira,
        availableBalanceKobo: _balanceKobo,
        narration: _transferNarration,
        pin: pin,
      ),
    );

    _isLoading = false;
    switch (result) {
      case Success(value: final data):
        _lastTransferReceipt = data;
        _balanceKobo -= data.totalNaira * 100;
        final newTx = BankingTransaction(
          id: 'tx_sent_${DateTime.now().millisecondsSinceEpoch}',
          initials: recipientInitials,
          title: data.recipientFullName,
          subtitle: 'Transfer · Just now',
          homeSubtitle: '${data.bankName} · Today, Just now',
          dateGroup: 'TODAY',
          amountFormatted: '-${NairaFormatter.formatWholeNaira(data.totalNaira)}',
          detailAmountFormatted:
              '-${NairaFormatter.formatKobo(data.totalNaira * 100)}',
          type: BankingTransactionType.transferOut,
          status: BankingTransactionStatus.successful,
          recipientName: data.recipientFullName,
          bankName: data.bankName,
          accountNumber: data.accountNumber,
          narration: data.narration,
          feeFormatted: NairaFormatter.formatKobo(data.feeNaira * 100),
          sessionId: data.sessionId,
          reference: data.reference,
          dateLabel: data.dateLabel,
        );
        _transactions = [newTx, ..._transactions];
        _selectedTransaction = newTx;
        notifyListeners();
        return true;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  // --- Airtime (`APP-06`) ---

  void selectAirtimeNetwork(TelecomNetwork network) {
    _airtimeNetwork = network;
    _errorMessage = null;
    notifyListeners();
  }

  void updateAirtimePhone(String value) {
    _airtimePhone = value;
    _errorMessage = null;
    notifyListeners();
  }

  void selectAirtimeAmount(int amount) {
    _airtimeAmount = amount;
    _errorMessage = null;
    notifyListeners();
  }

  Future<BankingTransaction?> submitAirtimePurchase() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await purchaseAirtimeUseCase(
      PurchaseAirtimeParams(
        networkName: _airtimeNetwork.name,
        phoneNumber: _airtimePhone,
        amountNaira: _airtimeAmount,
      ),
    );
    _isLoading = false;

    switch (result) {
      case Success(value: final data):
        _balanceKobo = (_balanceKobo - (_airtimeAmount * 100)).clamp(0, _balanceKobo);
        _transactions = [data, ..._transactions];
        _selectedTransaction = data;
        notifyListeners();
        return data;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return null;
    }
  }

  // --- Data (`APP-07`) ---

  void selectDataNetwork(TelecomNetwork network) {
    _dataNetwork = network;
    _errorMessage = null;
    notifyListeners();
  }

  void updateDataPhone(String value) {
    _dataPhone = value;
    _errorMessage = null;
    notifyListeners();
  }

  void selectDataCategory(String category) {
    if (_dataCategory == category) return;
    _dataCategory = category;
    final plans = filteredDataPlans;
    if (plans.isNotEmpty) {
      _selectedDataPlan = plans.length > 2 ? plans[2] : plans.first;
    }
    notifyListeners();
  }

  void selectDataPlan(DataBundlePlan plan) {
    _selectedDataPlan = plan;
    _errorMessage = null;
    notifyListeners();
  }

  Future<BankingTransaction?> submitDataPurchase() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await purchaseDataBundleUseCase(
      PurchaseDataBundleParams(
        networkName: _dataNetwork.name,
        phoneNumber: _dataPhone,
        plan: _selectedDataPlan,
      ),
    );
    _isLoading = false;

    switch (result) {
      case Success(value: final data):
        _balanceKobo =
            (_balanceKobo - (_selectedDataPlan.priceNaira * 100)).clamp(0, _balanceKobo);
        _transactions = [data, ..._transactions];
        _selectedTransaction = data;
        notifyListeners();
        return data;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return null;
    }
  }

  // --- Electricity (`APP-08`) ---

  void selectDisco(String disco) {
    _selectedDisco = disco;
    _errorMessage = null;
    notifyListeners();
    if (_meterNumber.replaceAll(RegExp(r'\D'), '').length >= 11) {
      verifyMeter();
    }
  }

  void setPrepaidMeter(bool isPrepaid) {
    if (_isPrepaidMeter == isPrepaid) return;
    _isPrepaidMeter = isPrepaid;
    notifyListeners();
    if (_meterNumber.replaceAll(RegExp(r'\D'), '').length >= 11) {
      verifyMeter();
    }
  }

  Future<void> updateMeterNumber(String value) async {
    _meterNumber = value;
    _errorMessage = null;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 11) {
      _verifiedMeter = null;
      notifyListeners();
      return;
    }
    await verifyMeter();
  }

  Future<void> verifyMeter() async {
    _isVerifyingMeter = true;
    _errorMessage = null;
    notifyListeners();

    final result = await verifyElectricityMeterUseCase(
      VerifyMeterParams(
        discoName: _selectedDisco,
        isPrepaid: _isPrepaidMeter,
        meterNumber: _meterNumber,
      ),
    );
    _isVerifyingMeter = false;

    switch (result) {
      case Success(value: final data):
        _verifiedMeter = data;
      case Err(:final failure):
        _verifiedMeter = null;
        _errorMessage = failure.message;
    }
    notifyListeners();
  }

  void updateElectricityAmount(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    _electricityAmount = int.tryParse(digits) ?? 0;
    _errorMessage = null;
    notifyListeners();
  }

  Future<BankingTransaction?> submitElectricityPayment() async {
    final meter = _verifiedMeter;
    if (meter == null) {
      _errorMessage = 'Enter a valid meter number first.';
      notifyListeners();
      return null;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await payElectricityUseCase(
      PayElectricityParams(
        meterInfo: meter,
        amountNaira: _electricityAmount,
      ),
    );
    _isLoading = false;

    switch (result) {
      case Success(value: final data):
        _balanceKobo =
            (_balanceKobo - (_electricityAmount * 100)).clamp(0, _balanceKobo);
        _transactions = [data, ..._transactions];
        _selectedTransaction = data;
        notifyListeners();
        return data;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return null;
    }
  }

  // --- History (`APP-09` & `APP-10`) ---

  void updateHistorySearch(String query) {
    _historySearchQuery = query;
    notifyListeners();
  }

  void setHistoryFilter(TransactionHistoryFilter filter) {
    _historyFilter = filter;
    notifyListeners();
  }

  void selectTransaction(BankingTransaction transaction) {
    _selectedTransaction = transaction;
    notifyListeners();
  }

  // --- Cards Waitlist (`APP-13`) ---

  Future<bool> joinCardWaitlist() async {
    if (_cardWaitlistJoined) return true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await joinCardWaitlistUseCase(const NoParams());
    _isLoading = false;

    switch (result) {
      case Success(value: final data):
        _cardWaitlistJoined = data;
        notifyListeners();
        return true;
      case Err(:final failure):
        _errorMessage = failure.message;
        notifyListeners();
        return false;
    }
  }

  // --- Notifications (`APP-15`) ---

  void markNotificationRead(String id) {
    _notifications = _notifications
        .map(
          (n) => n.id == id
              ? AppNotificationItem(
                  id: n.id,
                  title: n.title,
                  body: n.body,
                  timeAgo: n.timeAgo,
                  category: n.category,
                  isUnread: false,
                )
              : n,
        )
        .toList(growable: false);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications = _notifications
        .map(
          (n) => AppNotificationItem(
            id: n.id,
            title: n.title,
            body: n.body,
            timeAgo: n.timeAgo,
            category: n.category,
            isUnread: false,
          ),
        )
        .toList(growable: false);
    notifyListeners();
  }
}
