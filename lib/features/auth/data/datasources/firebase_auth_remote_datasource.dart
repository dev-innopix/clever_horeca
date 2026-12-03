import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/errors/auth_exception.dart';
import '../../domain/entities/auth_method.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/otp_challenge.dart';

class FirebaseAuthRemoteDataSource {
  final fb.FirebaseAuth? _injectedAuth;
  final FirebaseFunctions? _injectedFunctions;

  FirebaseAuthRemoteDataSource({
    fb.FirebaseAuth? firebaseAuth,
    FirebaseFunctions? functions,
  })  : _injectedAuth = firebaseAuth,
        _injectedFunctions = functions;

  fb.FirebaseAuth get _auth {
    if (_injectedAuth != null) return _injectedAuth;
    if (Firebase.apps.isEmpty) {
      throw const AuthAppException(
        type: AuthErrorType.firebaseConfig,
        message: 'Firebase is not initialized. Please check your Firebase configuration.',
      );
    }
    return fb.FirebaseAuth.instance;
  }

  FirebaseFunctions get _functions {
    if (_injectedFunctions != null) return _injectedFunctions;
    if (Firebase.apps.isEmpty) {
      throw const AuthAppException(
        type: AuthErrorType.firebaseConfig,
        message: 'Firebase is not initialized. Please check your Firebase configuration.',
      );
    }
    return FirebaseFunctions.instance;
  }

  Stream<AuthUser?> get authStateChanges {
    if (_injectedAuth == null && Firebase.apps.isEmpty) {
      return Stream<AuthUser?>.value(null);
    }
    return _auth.authStateChanges().map(
          (user) => user == null ? null : AuthUser.fromFirebaseUser(user),
        );
  }

  AuthUser? get currentUser {
    if (_injectedAuth == null && Firebase.apps.isEmpty) {
      return null;
    }
    final user = _auth.currentUser;
    return user == null ? null : AuthUser.fromFirebaseUser(user);
  }

  /// Calls the Cloud Function `requestEmailOtp` to generate & dispatch a 6-digit OTP.
  Future<OtpChallenge> sendEmailOtp({required String email}) async {
    try {
      final callable = _functions.httpsCallable(
        'requestEmailOtp',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
      );

      final response = await callable.call<Map<String, dynamic>>({
        'email': email,
      });

      final data = response.data;
      final cooldownSeconds = (data['cooldownSeconds'] as num?)?.toInt() ?? 60;
      final expiresInSeconds = (data['expiresInSeconds'] as num?)?.toInt() ?? 300;

      return OtpChallenge(
        method: AuthMethod.email,
        destination: email,
        cooldownSeconds: cooldownSeconds,
        expiresAt: DateTime.now().add(Duration(seconds: expiresInSeconds)),
      );
    } catch (error) {
      throw AuthExceptionMapper.map(error);
    }
  }

  /// Calls `verifyEmailOtp` on the server and signs in using the returned Firebase Custom Token.
  Future<AuthUser> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final callable = _functions.httpsCallable(
        'verifyEmailOtp',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
      );

      final response = await callable.call<Map<String, dynamic>>({
        'email': email,
        'otp': otp,
      });

      final customToken = response.data['customToken'] as String?;
      if (customToken == null || customToken.isEmpty) {
        throw const AuthAppException(
          type: AuthErrorType.unknown,
          message: 'Authentication server did not return a valid session token.',
        );
      }

      final credential = await _auth.signInWithCustomToken(customToken);
      final user = credential.user;
      if (user == null) {
        throw const AuthAppException(
          type: AuthErrorType.unknown,
          message: 'Unable to establish authenticated session.',
        );
      }

      return AuthUser.fromFirebaseUser(user);
    } catch (error) {
      throw AuthExceptionMapper.map(error);
    }
  }

  /// Sends a 6-digit SMS OTP via Firebase Phone Authentication.
  Future<OtpChallenge> sendPhoneOtp({
    required String phoneNumber,
    int? forceResendingToken,
  }) async {
    final completer = Completer<OtpChallenge>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        forceResendingToken: forceResendingToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (fb.PhoneAuthCredential credential) async {
          try {
            final userCredential = await _auth.signInWithCredential(credential);
            final fbUser = userCredential.user;
            if (!completer.isCompleted && fbUser != null) {
              completer.complete(
                OtpChallenge(
                  method: AuthMethod.phone,
                  destination: phoneNumber,
                  cooldownSeconds: 60,
                  expiresAt: DateTime.now().add(const Duration(minutes: 5)),
                  autoVerifiedUser: AuthUser.fromFirebaseUser(fbUser),
                ),
              );
            }
          } catch (error) {
            if (!completer.isCompleted) {
              completer.completeError(AuthExceptionMapper.map(error));
            }
          }
        },
        verificationFailed: (fb.FirebaseAuthException exception) {
          if (!completer.isCompleted) {
            completer.completeError(AuthExceptionMapper.map(exception));
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!completer.isCompleted) {
            completer.complete(
              OtpChallenge(
                method: AuthMethod.phone,
                destination: phoneNumber,
                verificationId: verificationId,
                resendToken: resendToken,
                cooldownSeconds: 60,
                expiresAt: DateTime.now().add(const Duration(minutes: 5)),
              ),
            );
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (!completer.isCompleted) {
            completer.complete(
              OtpChallenge(
                method: AuthMethod.phone,
                destination: phoneNumber,
                verificationId: verificationId,
                cooldownSeconds: 60,
                expiresAt: DateTime.now().add(const Duration(minutes: 5)),
              ),
            );
          }
        },
      );
    } catch (error) {
      if (!completer.isCompleted) {
        completer.completeError(AuthExceptionMapper.map(error));
      }
    }

    return completer.future.timeout(
      const Duration(seconds: 35),
      onTimeout: () => throw const AuthAppException(
        type: AuthErrorType.networkUnavailable,
        message: 'Phone verification request timed out. Please try again.',
      ),
    );
  }

  /// Signs in with PhoneAuthProvider credential using verificationId and 6-digit SMS code.
  Future<AuthUser> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = fb.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthAppException(
          type: AuthErrorType.unknown,
          message: 'Unable to establish authenticated session.',
        );
      }

      return AuthUser.fromFirebaseUser(user);
    } catch (error) {
      throw AuthExceptionMapper.map(error);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (error) {
      throw AuthExceptionMapper.map(error);
    }
  }
}
