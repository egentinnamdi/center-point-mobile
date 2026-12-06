import 'package:flutter/foundation.dart';
import '../../domain/entities/business_kyb_models.dart';
import '../../domain/usecases/business_kyb_use_cases.dart';

/// Presentation controller for Business KYB (`BUS-01..05`).
/// Depends strictly inward on Domain UseCases & Entities—zero Data imports.
final class BusinessKybController extends ChangeNotifier {
  BusinessKybController({
    required this.saveBusinessDetailsUseCase,
    required this.saveBusinessAddressTaxUseCase,
    required this.inviteDirectorUseCase,
    required this.uploadBusinessDocumentUseCase,
    required this.submitBusinessKybUseCase,
    bool prefillDemoInputs = true,
    this.useDevicePicker = false,
  })  : _businessName = prefillDemoInputs ? 'Okafor Ventures Ltd' : '',
        _businessType = 'Limited Liability Company (LTD)',
        _rcNumber = prefillDemoInputs ? 'RC 1845521' : '',
        _industry = prefillDemoInputs ? 'Retail & e-commerce' : '',
        _businessEmail = prefillDemoInputs ? 'accounts@okaforventures.ng' : '',
        _registeredAddress =
            prefillDemoInputs ? '14 Admiralty Way, Lekki Phase 1' : '',
        _stateLga = prefillDemoInputs ? 'Lagos · Eti-Osa' : '',
        _tin = prefillDemoInputs ? '24561987-0001' : '',
        _expectedMonthlyVolume = prefillDemoInputs ? '₦1m – ₦10m' : '',
        _authorizedConfirmed = prefillDemoInputs,
        _directors = prefillDemoInputs
            ? [
                const BusinessDirector(
                  id: 'dir_1',
                  initials: 'CO',
                  fullName: 'Chinedu Okafor',
                  roleLabel: 'Director',
                  sharePercent: 60,
                  isPrimaryApplicant: true,
                  status: DirectorKycStatus.verified,
                ),
                const BusinessDirector(
                  id: 'dir_2',
                  initials: 'NO',
                  fullName: 'Ngozi Okafor',
                  roleLabel: 'Director',
                  sharePercent: 40,
                  isPrimaryApplicant: false,
                  status: DirectorKycStatus.inviteSent,
                ),
              ]
            : <BusinessDirector>[],
        _documents = prefillDemoInputs
            ? [
                const BusinessDocumentItem(
                  id: 'doc_cac',
                  title: 'CAC Certificate',
                  description: 'Certificate of Incorporation',
                  status: DocumentUploadStatus.uploaded,
                  fileName: 'certificate_RC1845521.pdf',
                  fileSizeLabel: '1.2 MB',
                  uploadProgress: 100,
                ),
                const BusinessDocumentItem(
                  id: 'doc_memart',
                  title: 'Memorandum & Articles (MEMART)',
                  description: 'Company MEMART document',
                  status: DocumentUploadStatus.uploading,
                  fileName: 'memart_okafor.pdf',
                  fileSizeLabel: '3.4 MB',
                  uploadProgress: 64,
                ),
                const BusinessDocumentItem(
                  id: 'doc_status_report',
                  title: 'CAC Status Report',
                  description: 'Shows directors & shareholders',
                  status: DocumentUploadStatus.pending,
                ),
                const BusinessDocumentItem(
                  id: 'doc_address',
                  title: 'Proof of address',
                  description: 'Utility bill, not older than 3 months',
                  status: DocumentUploadStatus.pending,
                ),
              ]
            : [
                const BusinessDocumentItem(
                  id: 'doc_cac',
                  title: 'CAC Certificate',
                  description: 'Certificate of Incorporation',
                  status: DocumentUploadStatus.pending,
                ),
                const BusinessDocumentItem(
                  id: 'doc_memart',
                  title: 'Memorandum & Articles (MEMART)',
                  description: 'Company MEMART document',
                  status: DocumentUploadStatus.pending,
                ),
                const BusinessDocumentItem(
                  id: 'doc_status_report',
                  title: 'CAC Status Report',
                  description: 'Shows directors & shareholders',
                  status: DocumentUploadStatus.pending,
                ),
                const BusinessDocumentItem(
                  id: 'doc_address',
                  title: 'Proof of address',
                  description: 'Utility bill, not older than 3 months',
                  status: DocumentUploadStatus.pending,
                ),
              ];

  final SaveBusinessDetailsUseCase saveBusinessDetailsUseCase;
  final SaveBusinessAddressTaxUseCase saveBusinessAddressTaxUseCase;
  final InviteDirectorUseCase inviteDirectorUseCase;
  final UploadBusinessDocumentUseCase uploadBusinessDocumentUseCase;
  final SubmitBusinessKybUseCase submitBusinessKybUseCase;
  final bool useDevicePicker;

  static const List<String> businessTypes = [
    'Limited Liability Company (LTD)',
    'Business Name / Sole Proprietor (BN)',
    'Partnership / LLP',
  ];

  static const List<String> monthlyVolumeOptions = [
    'Under ₦1m',
    '₦1m – ₦10m',
    '₦10m – ₦50m',
    '₦50m+',
  ];

  String _businessName;
  String get businessName => _businessName;

  String _businessType;
  String get businessType => _businessType;

  String _rcNumber;
  String get rcNumber => _rcNumber;

  String _industry;
  String get industry => _industry;

  String _businessEmail;
  String get businessEmail => _businessEmail;

  String _registeredAddress;
  String get registeredAddress => _registeredAddress;

  String _stateLga;
  String get stateLga => _stateLga;

  String _tin;
  String get tin => _tin;

  String _expectedMonthlyVolume;
  String get expectedMonthlyVolume => _expectedMonthlyVolume;

  final List<BusinessDirector> _directors;
  List<BusinessDirector> get directors => List.unmodifiable(_directors);

  final List<BusinessDocumentItem> _documents;
  List<BusinessDocumentItem> get documents => List.unmodifiable(_documents);

  int get uploadedDocumentCount => _documents
      .where((d) => d.status == DocumentUploadStatus.uploaded)
      .length;

  bool _authorizedConfirmed;
  bool get authorizedConfirmed => _authorizedConfirmed;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  BusinessKybSubmission? _submission;
  BusinessKybSubmission? get submission => _submission;

  void updateBusinessName(String v) {
    _businessName = v;
    _clearError();
    notifyListeners();
  }

  void selectBusinessType(String v) {
    _businessType = v;
    notifyListeners();
  }

  void updateRcNumber(String v) {
    _rcNumber = v;
    _clearError();
    notifyListeners();
  }

  void updateIndustry(String v) {
    _industry = v;
    notifyListeners();
  }

  void updateBusinessEmail(String v) {
    _businessEmail = v;
    _clearError();
    notifyListeners();
  }

  void updateRegisteredAddress(String v) {
    _registeredAddress = v;
    _clearError();
    notifyListeners();
  }

  void updateStateLga(String v) {
    _stateLga = v;
    notifyListeners();
  }

  void updateTin(String v) {
    _tin = v;
    _clearError();
    notifyListeners();
  }

  void selectMonthlyVolume(String v) {
    _expectedMonthlyVolume = v;
    _clearError();
    notifyListeners();
  }

  void toggleAuthorizedConfirmed() {
    _authorizedConfirmed = !_authorizedConfirmed;
    _clearError();
    notifyListeners();
  }

  Future<bool> saveBusinessDetails() async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await saveBusinessDetailsUseCase(
      SaveBusinessDetailsParams(
        businessName: _businessName,
        businessType: _businessType,
        rcNumber: _rcNumber,
        industry: _industry,
        businessEmail: _businessEmail,
      ),
    );
    _isLoading = false;
    return result.fold(
      onSuccess: (_) {
        notifyListeners();
        return true;
      },
      onFailure: (f) {
        _errorMessage = f.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> saveAddressAndTax() async {
    if (_isLoading) return false;
    if (_expectedMonthlyVolume.trim().isEmpty) {
      _errorMessage = 'Select your expected monthly transaction volume.';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await saveBusinessAddressTaxUseCase(
      SaveBusinessAddressTaxParams(
        registeredAddress: _registeredAddress,
        stateLga: _stateLga,
        tin: _tin,
        expectedMonthlyVolume: _expectedMonthlyVolume,
      ),
    );
    _isLoading = false;
    return result.fold(
      onSuccess: (_) {
        notifyListeners();
        return true;
      },
      onFailure: (f) {
        _errorMessage = f.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> addDirector({
    required String fullName,
    required int sharePercent,
    required String emailOrPhone,
  }) async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await inviteDirectorUseCase(
      InviteDirectorParams(
        fullName: fullName,
        sharePercent: sharePercent,
        emailOrPhone: emailOrPhone,
      ),
    );
    _isLoading = false;
    return result.fold(
      onSuccess: (director) {
        _directors.add(director);
        notifyListeners();
        return true;
      },
      onFailure: (f) {
        _errorMessage = f.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<void> uploadDocument(
    String docId, {
    List<int>? fileBytes,
    String? fileName,
    String? mimeType,
  }) async {
    final idx = _documents.indexWhere((d) => d.id == docId);
    if (idx == -1) return;

    final current = _documents[idx];
    final sizeLabel = fileBytes != null
        ? (fileBytes.length >= 1024 * 1024
            ? '${(fileBytes.length / (1024 * 1024)).toStringAsFixed(1)} MB'
            : '${(fileBytes.length / 1024).ceil()} KB')
        : null;

    final payload = current.copyWith(
      status: DocumentUploadStatus.uploading,
      uploadProgress: 75,
      fileName: fileName ?? current.fileName,
      fileSizeLabel: sizeLabel ?? current.fileSizeLabel,
      fileBytes: fileBytes,
      mimeType: mimeType,
    );
    _documents[idx] = payload;
    _errorMessage = null;
    notifyListeners();

    final result = await uploadBusinessDocumentUseCase(payload);
    result.fold(
      onSuccess: (updated) => _documents[idx] = updated,
      onFailure: (f) {
        _documents[idx] = current;
        _errorMessage = f.message;
      },
    );
    notifyListeners();
  }

  Future<bool> submitForReview() async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await submitBusinessKybUseCase(
      SubmitBusinessKybParams(
        businessName: _businessName,
        authorizedConfirmed: _authorizedConfirmed,
      ),
    );
    _isLoading = false;
    return result.fold(
      onSuccess: (sub) {
        _submission = sub;
        notifyListeners();
        return true;
      },
      onFailure: (f) {
        _errorMessage = f.message;
        notifyListeners();
        return false;
      },
    );
  }

  void _clearError() {
    if (_errorMessage != null) _errorMessage = null;
  }
}
