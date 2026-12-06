import 'package:flutter/foundation.dart';
import '../../domain/entities/individual_kyc_submission.dart';
import '../../domain/entities/selfie_capture_payload.dart';
import '../../domain/usecases/complete_kyc_use_cases.dart';
import '../../domain/usecases/submit_personal_details_use_case.dart';
import '../../domain/usecases/verify_identity_number_use_case.dart';

/// Presentation controller for Individual KYC (`IND-01..05`).
/// Depends strictly inward on Domain UseCases & Entities—zero Data imports.
final class IndividualKycController extends ChangeNotifier {
  IndividualKycController({
    required this.submitPersonalDetailsUseCase,
    required this.verifyIdentityNumberUseCase,
    required this.captureSelfieMatchUseCase,
    required this.createTransactionPinUseCase,
    bool prefillDemoInputs = true,
    this.useDeviceCamera = false,
  })  : _firstName = prefillDemoInputs ? 'Adaeze' : '',
        _lastName = prefillDemoInputs ? 'Nwosu' : '',
        _dateOfBirth = prefillDemoInputs ? '14 / 03 / 1996' : '',
        _gender = prefillDemoInputs ? 'female' : '',
        _address = prefillDemoInputs ? '14 Admiralty Way, Lekki, Lagos' : '',
        _email = prefillDemoInputs ? 'adaeze.nwosu@gmail.com' : '',
        _idNumber = prefillDemoInputs ? '1234 5678 901' : '';

  final SubmitPersonalDetailsUseCase submitPersonalDetailsUseCase;
  final VerifyIdentityNumberUseCase verifyIdentityNumberUseCase;
  final CaptureSelfieMatchUseCase captureSelfieMatchUseCase;
  final CreateTransactionPinUseCase createTransactionPinUseCase;

  /// When `true` (live backend mode), `SelfieVerificationPage` invokes the device camera
  /// before falling back cleanly on platforms without camera hardware.
  final bool useDeviceCamera;

  String _firstName;
  String get firstName => _firstName;

  String _lastName;
  String get lastName => _lastName;

  String _dateOfBirth;
  String get dateOfBirth => _dateOfBirth;

  String _gender;
  String get gender => _gender;

  String _address;
  String get address => _address;

  String _email;
  String get email => _email;

  String _referralCode = '';
  String get referralCode => _referralCode;

  IdentityIdType _idType = IdentityIdType.nin;
  IdentityIdType get idType => _idType;

  String _idNumber;
  String get idNumber => _idNumber;

  int _selfieMatchScore = 98;
  int get selfieMatchScore => _selfieMatchScore;

  Uint8List? _capturedSelfieBytes;
  Uint8List? get capturedSelfieBytes => _capturedSelfieBytes;

  String _pin = '';
  String get pin => _pin;

  IndividualKycSubmission? _completedSubmission;
  IndividualKycSubmission? get completedSubmission => _completedSubmission;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String get provisionedFirstName {
    final fromSub = _completedSubmission?.firstName.trim() ?? '';
    if (fromSub.isNotEmpty) return fromSub;
    return _firstName.trim();
  }

  String get fullName {
    final fromSub = _completedSubmission?.fullName.trim() ?? '';
    if (fromSub.isNotEmpty) return fromSub;
    return '$_firstName $_lastName'.trim();
  }

  String get provisionedAccountNumber =>
      _completedSubmission?.accountNumber ?? '';
  String get provisionedBankName => _completedSubmission?.bankName ?? '9PSB';

  void updateFirstName(String value) {
    _firstName = value;
    _clearError();
    notifyListeners();
  }

  void updateLastName(String value) {
    _lastName = value;
    _clearError();
    notifyListeners();
  }

  void updateDateOfBirth(String value) {
    _dateOfBirth = value;
    _clearError();
    notifyListeners();
  }

  void selectGender(String value) {
    if (_gender == value) return;
    _gender = value;
    _clearError();
    notifyListeners();
  }

  void updateAddress(String value) {
    _address = value;
    _clearError();
    notifyListeners();
  }

  void updateEmail(String value) {
    _email = value;
    _clearError();
    notifyListeners();
  }

  void updateReferralCode(String value) {
    _referralCode = value;
    notifyListeners();
  }

  void selectIdType(IdentityIdType type) {
    if (_idType == type) return;
    _idType = type;
    _clearError();
    notifyListeners();
  }

  void updateIdNumber(String value) {
    _idNumber = value;
    _clearError();
    notifyListeners();
  }

  void setErrorMessage(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<bool> submitPersonalDetails() async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await submitPersonalDetailsUseCase(
      SubmitPersonalDetailsParams(
        firstName: _firstName,
        lastName: _lastName,
        dateOfBirth: _dateOfBirth,
        gender: _gender,
        address: _address,
        email: _email,
        referralCode: _referralCode.isEmpty ? null : _referralCode,
      ),
    );

    _isLoading = false;
    return result.fold(
      onSuccess: (_) {
        notifyListeners();
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> submitIdentityNumber() async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await verifyIdentityNumberUseCase(
      VerifyIdentityParams(idType: _idType, idNumber: _idNumber),
    );

    _isLoading = false;
    return result.fold(
      onSuccess: (_) {
        notifyListeners();
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> captureSelfie({SelfieCapturePayload? payload}) async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    if (payload != null) {
      _capturedSelfieBytes = payload.imageBytes;
    }
    notifyListeners();

    final result = await captureSelfieMatchUseCase(
      CaptureSelfieParams(payload: payload),
    );
    _isLoading = false;
    return result.fold(
      onSuccess: (score) {
        _selfieMatchScore = score;
        _pin = '';
        notifyListeners();
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
    );
  }

  /// Appends a PIN digit and returns `true` once all 4 digits are entered.
  bool appendPinDigit(String digit) {
    if (_pin.length >= 4 || _isLoading) return false;
    _pin = '$_pin$digit';
    _clearError();
    notifyListeners();
    return _pin.length == 4;
  }

  void deletePinDigit() {
    if (_pin.isEmpty || _isLoading) return;
    _pin = _pin.substring(0, _pin.length - 1);
    _clearError();
    notifyListeners();
  }

  Future<bool> submitPin() async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await createTransactionPinUseCase(
      CreateTransactionPinParams(pin: _pin),
    );

    _isLoading = false;
    return result.fold(
      onSuccess: (submission) {
        _completedSubmission = submission;
        notifyListeners();
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        _pin = '';
        notifyListeners();
        return false;
      },
    );
  }

  void reset() {
    _capturedSelfieBytes = null;
    _pin = '';
    _completedSubmission = null;
    _errorMessage = null;
    notifyListeners();
  }

  void _clearError() {
    if (_errorMessage != null) _errorMessage = null;
  }
}
