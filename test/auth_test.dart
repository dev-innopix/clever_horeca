import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:clever_horeca/core/constants/country_codes.dart';
import 'package:clever_horeca/core/errors/auth_exception.dart';
import 'package:clever_horeca/core/utils/input_validators.dart';
import 'package:clever_horeca/features/auth/domain/entities/auth_method.dart';
import 'package:clever_horeca/features/auth/domain/entities/auth_user.dart';
import 'package:clever_horeca/features/auth/domain/entities/otp_challenge.dart';
import 'package:clever_horeca/features/auth/domain/repositories/auth_repository.dart';
import 'package:clever_horeca/features/auth/presentation/providers/auth_provider.dart';

class FakeAuthRepository implements AuthRepository {
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _user;

  bool failNextVerify = false;
  bool failWithExpired = false;
  int sendEmailCalls = 0;
  int sendPhoneCalls = 0;

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  @override
  AuthUser? get currentUser => _user;

  void emitInitialUser(AuthUser? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  Future<OtpChallenge> sendEmailOtp({required String email}) async {
    sendEmailCalls++;
    return OtpChallenge(
      method: AuthMethod.email,
      destination: email,
      cooldownSeconds: 60,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
  }

  @override
  Future<AuthUser> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    if (failWithExpired) {
      throw const AuthAppException(
        type: AuthErrorType.expiredOtp,
        message: 'This verification code has expired.',
      );
    }
    if (failNextVerify || otp != '123456') {
      throw const AuthAppException(
        type: AuthErrorType.invalidOtp,
        message: 'Incorrect verification code.',
      );
    }
    _user = AuthUser(
      uid: 'uid_email_1',
      email: email,
      isEmailVerified: true,
      authMethod: AuthMethod.email,
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<OtpChallenge> sendPhoneOtp({
    required String phoneNumber,
    int? forceResendingToken,
  }) async {
    sendPhoneCalls++;
    return OtpChallenge(
      method: AuthMethod.phone,
      destination: phoneNumber,
      verificationId: 'ver_id_123',
      resendToken: 99,
      cooldownSeconds: 60,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
  }

  @override
  Future<AuthUser> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    if (smsCode != '654321') {
      throw const AuthAppException(
        type: AuthErrorType.invalidOtp,
        message: 'The verification code you entered is incorrect.',
      );
    }
    _user = const AuthUser(
      uid: 'uid_phone_1',
      phoneNumber: '+919876543210',
      authMethod: AuthMethod.phone,
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  group('InputValidators', () {
    test('validates emails accurately', () {
      expect(InputValidators.validateEmail('user@cleverserve.com'), isNull);
      expect(InputValidators.validateEmail(''), isNotNull);
      expect(InputValidators.validateEmail('invalid-email'), isNotNull);
      expect(InputValidators.validateEmail('a@b'), isNotNull);
    });

    test('validates Indian (+91) mobile numbers and formats E.164', () {
      const india = CountryCodes.defaultCountry;
      expect(
        InputValidators.validatePhoneNumber('9876543210', country: india),
        isNull,
      );
      expect(
        InputValidators.validatePhoneNumber('1234567890', country: india),
        isNotNull,
      );
      expect(
        InputValidators.validatePhoneNumber('98765', country: india),
        isNotNull,
      );
      expect(
        InputValidators.formatE164(country: india, rawPhone: '98765 43210'),
        equals('+919876543210'),
      );
    });
  });

  group('AuthProvider', () {
    late FakeAuthRepository repo;
    late AuthProvider provider;

    setUp(() {
      repo = FakeAuthRepository();
      provider = AuthProvider(authRepository: repo);
    });

    tearDown(() {
      provider.dispose();
      repo.dispose();
    });

    test('defaults to Email method and +91 country code', () {
      expect(provider.selectedMethod, equals(AuthMethod.email));
      expect(provider.selectedCountry.dialCode, equals('+91'));
      expect(provider.isAuthenticated, isFalse);
    });

    test('Email OTP flow requests, starts cooldown, verifies and authenticates', () async {
      final sent = await provider.requestOtp('jade@cleverserve.com');
      expect(sent, isTrue);
      expect(repo.sendEmailCalls, equals(1));
      expect(provider.pendingChallenge?.destination, equals('jade@cleverserve.com'));
      expect(provider.resendCooldownSeconds, equals(60));
      expect(provider.canResend, isFalse);

      // Invalid OTP returns false with error message
      final failedVerify = await provider.verifyOtp('000000');
      expect(failedVerify, isFalse);
      expect(provider.errorMessage, isNotNull);
      expect(provider.isAuthenticated, isFalse);

      // Valid OTP succeeds
      final verified = await provider.verifyOtp('123456');
      expect(verified, isTrue);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser?.email, equals('jade@cleverserve.com'));
      expect(provider.pendingChallenge, isNull);
    });

    test('Phone OTP flow sends E.164 number and verifies SMS code', () async {
      provider.setAuthMethod(AuthMethod.phone);
      final sent = await provider.requestOtp('9876543210');

      expect(sent, isTrue);
      expect(repo.sendPhoneCalls, equals(1));
      expect(provider.pendingChallenge?.destination, equals('+919876543210'));
      expect(provider.pendingChallenge?.verificationId, equals('ver_id_123'));

      final verified = await provider.verifyOtp('654321');
      expect(verified, isTrue);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser?.phoneNumber, equals('+919876543210'));
    });

    test('signOut clears authentication state', () async {
      await provider.requestOtp('jade@cleverserve.com');
      await provider.verifyOtp('123456');
      expect(provider.isAuthenticated, isTrue);

      await provider.signOut();
      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentUser, isNull);
    });
  });
}
