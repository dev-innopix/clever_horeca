import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/country_codes.dart';
import '../../../../core/errors/auth_exception.dart';
import '../../../../core/utils/input_validators.dart';
import '../../domain/entities/auth_method.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/otp_challenge.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  StreamSubscription<AuthUser?>? _authSubscription;
  Timer? _cooldownTimer;

  AuthUser? _currentUser;
  bool _isInitialized = false;

  AuthMethod _selectedMethod = AuthMethod.email;
  CountryCode _selectedCountry = CountryCodes.defaultCountry;
  OtpChallenge? _pendingChallenge;

  bool _isSendingOtp = false;
  bool _isVerifyingOtp = false;
  bool _isResendingOtp = false;
  String? _errorMessage;
  int _resendCooldownSeconds = 0;

  AuthProvider({required this._authRepository}) {
    _currentUser = _authRepository.currentUser;
    _authSubscription = _authRepository.authStateChanges.listen(
      _onAuthStateChanged,
    );
  }

  // Getters
  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isInitialized => _isInitialized;

  AuthMethod get selectedMethod => _selectedMethod;
  CountryCode get selectedCountry => _selectedCountry;
  OtpChallenge? get pendingChallenge => _pendingChallenge;

  bool get isSendingOtp => _isSendingOtp;
  bool get isVerifyingOtp => _isVerifyingOtp;
  bool get isResendingOtp => _isResendingOtp;
  bool get isBusy => _isSendingOtp || _isVerifyingOtp || _isResendingOtp;

  String? get errorMessage => _errorMessage;
  int get resendCooldownSeconds => _resendCooldownSeconds;
  bool get canResend => _resendCooldownSeconds == 0 && !_isResendingOtp;

  void _onAuthStateChanged(AuthUser? user) {
    _currentUser = user;
    _isInitialized = true;
    if (user != null) {
      _pendingChallenge = null;
      _stopCooldownTimer();
    }
    notifyListeners();
  }

  void setAuthMethod(AuthMethod method) {
    if (_selectedMethod == method || isBusy) return;
    _selectedMethod = method;
    _errorMessage = null;
    notifyListeners();
  }

  void setCountryCode(CountryCode country) {
    if (_selectedCountry.isoCode == country.isoCode &&
        _selectedCountry.dialCode == country.dialCode) {
      return;
    }
    _selectedCountry = country;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Validates the email or mobile input and requests an OTP.
  Future<bool> requestOtp(String rawInput) async {
    if (isBusy) return false;

    final validationError = _validateInput(rawInput);
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _isSendingOtp = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final OtpChallenge challenge;
      if (_selectedMethod == AuthMethod.email) {
        final email = InputValidators.sanitizeEmail(rawInput);
        challenge = await _authRepository.sendEmailOtp(email: email);
      } else {
        final phoneE164 = InputValidators.formatE164(
          country: _selectedCountry,
          rawPhone: rawInput,
        );
        challenge = await _authRepository.sendPhoneOtp(phoneNumber: phoneE164);
      }

      if (challenge.isAutoVerified && challenge.autoVerifiedUser != null) {
        _currentUser = challenge.autoVerifiedUser;
        _pendingChallenge = null;
        _isSendingOtp = false;
        notifyListeners();
        return true;
      }

      _pendingChallenge = challenge;
      _startCooldownTimer(challenge.cooldownSeconds);
      _isSendingOtp = false;
      notifyListeners();
      return true;
    } catch (error) {
      final mapped = AuthExceptionMapper.map(error);
      _errorMessage = mapped.message;
      if (mapped.retryAfterSeconds != null && mapped.retryAfterSeconds! > 0) {
        _startCooldownTimer(mapped.retryAfterSeconds!);
      }
      _isSendingOtp = false;
      notifyListeners();
      return false;
    }
  }

  /// Verifies the 6-digit OTP against Firebase Phone Auth or Cloud Functions Email Auth.
  Future<bool> verifyOtp(String rawOtp) async {
    if (isBusy) return false;

    final challenge = _pendingChallenge;
    if (challenge == null) {
      _errorMessage =
          'Your verification session has expired. Please request a new code.';
      notifyListeners();
      return false;
    }

    final cleanOtp = rawOtp.replaceAll(RegExp(r'\D'), '');
    if (cleanOtp.length != 6) {
      _errorMessage = 'Please enter the complete 6-digit verification code.';
      notifyListeners();
      return false;
    }

    _isVerifyingOtp = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final AuthUser user;
      if (challenge.method == AuthMethod.email) {
        user = await _authRepository.verifyEmailOtp(
          email: challenge.destination,
          otp: cleanOtp,
        );
      } else {
        final verificationId = challenge.verificationId;
        if (verificationId == null || verificationId.isEmpty) {
          throw const AuthAppException(
            type: AuthErrorType.sessionExpired,
            message:
                'Phone verification session is invalid. Please request a new code.',
          );
        }
        user = await _authRepository.verifyPhoneOtp(
          verificationId: verificationId,
          smsCode: cleanOtp,
        );
      }

      _currentUser = user;
      _pendingChallenge = null;
      _stopCooldownTimer();
      _isVerifyingOtp = false;
      notifyListeners();
      return true;
    } catch (error) {
      final mapped = AuthExceptionMapper.map(error);
      _errorMessage = mapped.message;
      _isVerifyingOtp = false;
      notifyListeners();
      return false;
    }
  }

  /// Re-dispatches an OTP if the 60-second cooldown has elapsed.
  Future<bool> resendOtp() async {
    if (!canResend || _pendingChallenge == null) return false;

    final challenge = _pendingChallenge!;
    _isResendingOtp = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final OtpChallenge refreshed;
      if (challenge.method == AuthMethod.email) {
        refreshed = await _authRepository.sendEmailOtp(
          email: challenge.destination,
        );
      } else {
        refreshed = await _authRepository.sendPhoneOtp(
          phoneNumber: challenge.destination,
          forceResendingToken: challenge.resendToken,
        );
      }

      if (refreshed.isAutoVerified && refreshed.autoVerifiedUser != null) {
        _currentUser = refreshed.autoVerifiedUser;
        _pendingChallenge = null;
        _stopCooldownTimer();
        _isResendingOtp = false;
        notifyListeners();
        return true;
      }

      _pendingChallenge = refreshed;
      _startCooldownTimer(refreshed.cooldownSeconds);
      _isResendingOtp = false;
      notifyListeners();
      return true;
    } catch (error) {
      final mapped = AuthExceptionMapper.map(error);
      _errorMessage = mapped.message;
      if (mapped.retryAfterSeconds != null && mapped.retryAfterSeconds! > 0) {
        _startCooldownTimer(mapped.retryAfterSeconds!);
      }
      _isResendingOtp = false;
      notifyListeners();
      return false;
    }
  }

  /// Clears the pending OTP challenge so the user can edit their email or phone number.
  void cancelChallenge() {
    _pendingChallenge = null;
    _errorMessage = null;
    _stopCooldownTimer();
    notifyListeners();
  }

  Future<void> signOut() async {
    _errorMessage = null;
    try {
      await _authRepository.signOut();
      _currentUser = null;
      _pendingChallenge = null;
      _stopCooldownTimer();
      notifyListeners();
    } catch (error) {
      final mapped = AuthExceptionMapper.map(error);
      _errorMessage = mapped.message;
      notifyListeners();
    }
  }

  String? _validateInput(String rawInput) {
    if (_selectedMethod == AuthMethod.email) {
      return InputValidators.validateEmail(rawInput);
    }
    return InputValidators.validatePhoneNumber(
      rawInput,
      country: _selectedCountry,
    );
  }

  void _startCooldownTimer(int seconds) {
    _stopCooldownTimer();
    _resendCooldownSeconds = seconds;
    if (seconds <= 0) return;

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCooldownSeconds <= 1) {
        _resendCooldownSeconds = 0;
        timer.cancel();
      } else {
        _resendCooldownSeconds--;
      }
      notifyListeners();
    });
  }

  void _stopCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    _resendCooldownSeconds = 0;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _stopCooldownTimer();
    super.dispose();
  }
}
