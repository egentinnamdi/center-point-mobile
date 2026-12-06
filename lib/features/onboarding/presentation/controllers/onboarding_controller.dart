import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/usecase/use_case.dart';
import '../../domain/entities/account_type.dart';
import '../../domain/entities/otp_verification.dart';
import '../../domain/entities/session_status.dart';
import '../../domain/usecases/check_session_use_case.dart';
import '../../domain/usecases/logout_use_case.dart';
import '../../domain/usecases/request_otp_use_case.dart';
import '../../domain/usecases/resend_otp_use_case.dart';
import '../../domain/usecases/verify_otp_use_case.dart';

/// Presentation state controller for `ONB-01..05`.
///
/// Depends strictly inward on Domain [UseCase]s and Entities—zero Data imports.
final class OnboardingController extends ChangeNotifier {
  OnboardingController({
    required this.checkSessionUseCase,
    required this.requestOtpUseCase,
    required this.resendOtpUseCase,
    required this.verifyOtpUseCase,
    this.logoutUseCase,
    bool prefillDemoInputs = true,
  })  : _phoneNumber = prefillDemoInputs ? '803 456 7890' : '',
        _agreedToTerms = prefillDemoInputs;

  final CheckSessionUseCase checkSessionUseCase;
  final RequestOtpUseCase requestOtpUseCase;
  final ResendOtpUseCase resendOtpUseCase;
  final VerifyOtpUseCase verifyOtpUseCase;
  final LogoutUseCase? logoutUseCase;

  AccountType _selectedAccountType = AccountType.individual;
  AccountType get selectedAccountType => _selectedAccountType;

  bool _isSignInFlow = false;
  bool get isSignInFlow => _isSignInFlow;

  String _countryIso = 'NG';
  String get countryIso => _countryIso;

  String _dialCode = '+234';
  String get dialCode => _dialCode;

  String _phoneNumber;
  String get phoneNumber => _phoneNumber;

  bool _agreedToTerms;
  bool get agreedToTerms => _agreedToTerms;

  String _activeChallengeId = '';
  String _onboardingToken = '';
  String get onboardingToken => _onboardingToken;

  String? _maskedDestination;
  String? _devOtp;
  String? get devOtp => _devOtp;

  SessionStatus? _lastSessionStatus;
  SessionStatus? get lastSessionStatus => _lastSessionStatus;

  OtpVerification? _lastVerification;
  OtpVerification? get lastVerification => _lastVerification;

  String _otpCode = '';
  String get otpCode => _otpCode;

  int _resendSeconds = 45;
  int get resendSeconds => _resendSeconds;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Timer? _resendTimer;

  String get formattedDestination {
    if (_maskedDestination != null && _maskedDestination!.trim().isNotEmpty) {
      return _maskedDestination!;
    }
    final trimmed = _phoneNumber.trim();
    if (trimmed.isEmpty) return _dialCode;
    return '$_dialCode $trimmed';
  }

  String get formattedResendTimer {
    final mins = _resendSeconds ~/ 60;
    final secs = (_resendSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  bool get canSendCode {
    final digitsOnly = _phoneNumber.replaceAll(RegExp(r'\D'), '');
    final termsOk = _isSignInFlow || _agreedToTerms;
    return digitsOnly.length >= 10 && termsOk && !_isLoading;
  }

  bool get canVerifyOtp => _otpCode.length == 6 && !_isLoading;

  bool get lastSessionPndActive => _lastSessionStatus?.pndActive ?? false;
  bool get lastSessionIsBusiness =>
      _lastSessionStatus?.accountType == AccountType.business;

  void beginGetStarted() {
    _isSignInFlow = false;
    _errorMessage = null;
    notifyListeners();
  }

  void beginSignIn() {
    _isSignInFlow = true;
    _selectedAccountType = AccountType.individual;
    _agreedToTerms = true;
    _errorMessage = null;
    notifyListeners();
  }

  void selectAccountType(AccountType type) {
    if (_selectedAccountType == type) return;
    _selectedAccountType = type;
    notifyListeners();
  }

  void setCountry({required String iso, required String dialCode}) {
    _countryIso = iso;
    _dialCode = dialCode;
    notifyListeners();
  }

  void updatePhoneNumber(String raw) {
    _phoneNumber = raw;
    if (_errorMessage != null) _errorMessage = null;
    notifyListeners();
  }

  void toggleTermsAgreement() {
    _agreedToTerms = !_agreedToTerms;
    if (_errorMessage != null) _errorMessage = null;
    notifyListeners();
  }

  Future<bool> checkExistingSession() async {
    final result = await checkSessionUseCase(const NoParams());
    return result.fold(
      onSuccess: (status) {
        _lastSessionStatus = status;
        return status.hasActiveSession;
      },
      onFailure: (_) {
        _lastSessionStatus = null;
        return false;
      },
    );
  }

  Future<bool> requestOtpCode() async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    _devOtp = null;
    notifyListeners();

    final result = await requestOtpUseCase(
      RequestOtpParams(
        dialCode: _dialCode,
        phoneNumber: _phoneNumber,
        accountType: _selectedAccountType,
        isSignIn: _isSignInFlow,
        agreedToTerms: _isSignInFlow ? true : _agreedToTerms,
      ),
    );

    _isLoading = false;
    return result.fold(
      onSuccess: (challenge) {
        _activeChallengeId = challenge.challengeId;
        _maskedDestination = challenge.maskedDestination;
        _devOtp = challenge.devOtp;
        _otpCode = '';
        _startResendCountdown(challenge.resendCooldownSeconds);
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

  void appendOtpDigit(String digit) {
    if (_otpCode.length >= 6 || _isLoading) return;
    _otpCode = '$_otpCode$digit';
    if (_errorMessage != null) _errorMessage = null;
    notifyListeners();
  }

  void fillOtpCode(String code) {
    final digits = code.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty || _isLoading) return;
    _otpCode = digits.length > 6 ? digits.substring(0, 6) : digits;
    _errorMessage = null;
    notifyListeners();
  }

  void deleteLastOtpDigit() {
    if (_otpCode.isEmpty || _isLoading) return;
    _otpCode = _otpCode.substring(0, _otpCode.length - 1);
    if (_errorMessage != null) _errorMessage = null;
    notifyListeners();
  }

  Future<void> resendOtpCode() async {
    if (_resendSeconds > 0 || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await resendOtpUseCase(
      ResendOtpParams(
        challengeId: _activeChallengeId.isEmpty
            ? 'chg_stub_fallback'
            : _activeChallengeId,
      ),
    );

    _isLoading = false;
    result.fold(
      onSuccess: (challenge) {
        _activeChallengeId = challenge.challengeId;
        _devOtp = challenge.devOtp;
        _otpCode = '';
        _startResendCountdown(challenge.resendCooldownSeconds);
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
      },
    );
    notifyListeners();
  }

  Future<bool> verifyOtpCode() async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await verifyOtpUseCase(
      VerifyOtpParams(
        challengeId: _activeChallengeId.isEmpty
            ? 'chg_stub_fallback'
            : _activeChallengeId,
        otpCode: _otpCode,
      ),
    );

    _isLoading = false;
    return result.fold(
      onSuccess: (verification) {
        if (!verification.verified) {
          _errorMessage = 'Invalid code. Check the SMS and try again.';
          notifyListeners();
          return false;
        }
        _lastVerification = verification;
        _onboardingToken = verification.onboardingToken;
        _devOtp = null;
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

  /// Resolves the exact route after `ONB-05` OTP verification succeeds,
  /// handling completed Sign In (PND vs Verified) and resumable Sign Up steps.
  String resolvePostOtpRoute() {
    final verification = _lastVerification;
    if (_isSignInFlow || (verification?.isExistingAccount ?? false)) {
      if (verification?.pndActive ?? false) {
        return AppRoutes.pndHomeRestricted;
      }
      return AppRoutes.appHome;
    }

    if (_selectedAccountType == AccountType.business) {
      return switch (verification?.nextStep) {
        'business_address_tax' => AppRoutes.busAddressTax,
        'business_directors' => AppRoutes.busDirectors,
        'business_documents' => AppRoutes.busDocuments,
        'business_review' => AppRoutes.busReviewSubmit,
        _ => AppRoutes.busDetails,
      };
    }

    return switch (verification?.nextStep) {
      'identity_verification' => AppRoutes.indBvnNin,
      'face_verification' => AppRoutes.indSelfieVerification,
      'create_pin' => AppRoutes.indCreatePin,
      _ => AppRoutes.indPersonalDetails,
    };
  }

  Future<void> logout() async {
    _resendTimer?.cancel();
    _onboardingToken = '';
    _activeChallengeId = '';
    _otpCode = '';
    _devOtp = null;
    _lastSessionStatus = null;
    _lastVerification = null;
    _errorMessage = null;
    if (logoutUseCase != null) {
      await logoutUseCase!(const NoParams());
    }
    notifyListeners();
  }

  void _startResendCountdown(int seconds) {
    _resendTimer?.cancel();
    _resendSeconds = seconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds <= 1) {
        _resendSeconds = 0;
        timer.cancel();
      } else {
        _resendSeconds -= 1;
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }
}
