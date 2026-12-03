import 'dart:async';
import 'dart:io';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum AuthErrorType {
  invalidInput,
  invalidOtp,
  expiredOtp,
  tooManyRequests,
  cooldownActive,
  networkUnavailable,
  firebaseConfig,
  sessionExpired,
  userDisabled,
  unknown,
}

/// Domain-level authentication exception with user-friendly messaging.
class AuthAppException implements Exception {
  final String message;
  final AuthErrorType type;
  final int? retryAfterSeconds;

  const AuthAppException({
    required this.message,
    required this.type,
    this.retryAfterSeconds,
  });

  @override
  String toString() => message;
}

/// Maps platform, Firebase Auth, and Cloud Functions exceptions into clear messages.
abstract final class AuthExceptionMapper {
  static AuthAppException map(Object error) {
    if (error is AuthAppException) return error;

    if (error is SocketException) {
      return const AuthAppException(
        type: AuthErrorType.networkUnavailable,
        message: 'No internet connection. Please check your network and try again.',
      );
    }

    if (error is TimeoutException) {
      return const AuthAppException(
        type: AuthErrorType.networkUnavailable,
        message: 'The request timed out. Please check your connection and try again.',
      );
    }

    if (error is FirebaseAuthException) {
      return _mapFirebaseAuthException(error);
    }

    if (error is FirebaseFunctionsException) {
      return _mapFirebaseFunctionsException(error);
    }

    if (error is FirebaseException) {
      if (error.code == 'no-app' || error.plugin == 'firebase_core') {
        return const AuthAppException(
          type: AuthErrorType.firebaseConfig,
          message:
              'Firebase is not properly configured for this build. Please verify your Firebase configuration.',
        );
      }
    }

    return const AuthAppException(
      type: AuthErrorType.unknown,
      message: 'Something went wrong while authenticating. Please try again.',
    );
  }

  static AuthAppException _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return const AuthAppException(
          type: AuthErrorType.invalidInput,
          message: 'Please enter a valid mobile number with the correct country code.',
        );
      case 'invalid-verification-code':
        return const AuthAppException(
          type: AuthErrorType.invalidOtp,
          message: 'The verification code you entered is incorrect. Please check and try again.',
        );
      case 'code-expired':
      case 'session-expired':
        return const AuthAppException(
          type: AuthErrorType.expiredOtp,
          message: 'Your verification code has expired. Please tap Resend Code to get a new one.',
        );
      case 'invalid-verification-id':
        return const AuthAppException(
          type: AuthErrorType.sessionExpired,
          message: 'Your verification session has expired. Please request a new code.',
        );
      case 'too-many-requests':
      case 'quota-exceeded':
        return const AuthAppException(
          type: AuthErrorType.tooManyRequests,
          message: 'Too many verification attempts. Please wait a few minutes before trying again.',
        );
      case 'network-request-failed':
        return const AuthAppException(
          type: AuthErrorType.networkUnavailable,
          message: 'Network error. Please check your internet connection and try again.',
        );
      case 'user-disabled':
        return const AuthAppException(
          type: AuthErrorType.userDisabled,
          message: 'This account has been disabled. Please contact your administrator.',
        );
      case 'user-token-expired':
      case 'requires-recent-login':
        return const AuthAppException(
          type: AuthErrorType.sessionExpired,
          message: 'Your session has expired. Please log in again.',
        );
      case 'app-not-authorized':
      case 'missing-client-identifier':
      case 'captcha-check-failed':
      case 'web-context-cancelled':
      case 'operation-not-allowed':
        return const AuthAppException(
          type: AuthErrorType.firebaseConfig,
          message:
              'Phone authentication is not authorized or configured for this app. Please verify Firebase Phone Auth setup.',
        );
      case 'invalid-custom-token':
      case 'custom-token-mismatch':
        return const AuthAppException(
          type: AuthErrorType.firebaseConfig,
          message:
              'Authentication token mismatch. Please verify your Firebase project configuration.',
        );
      default:
        return const AuthAppException(
          type: AuthErrorType.unknown,
          message: 'Authentication failed. Please try again.',
        );
    }
  }

  static AuthAppException _mapFirebaseFunctionsException(
    FirebaseFunctionsException e,
  ) {
    final details = e.details;
    int? retryAfter;
    if (details is Map && details['retryAfterSeconds'] is int) {
      retryAfter = details['retryAfterSeconds'] as int;
    }

    switch (e.code) {
      case 'invalid-argument':
        return AuthAppException(
          type: AuthErrorType.invalidOtp,
          message: e.message?.isNotEmpty == true
              ? e.message!
              : 'The entered verification code or email is invalid.',
        );
      case 'deadline-exceeded':
        return const AuthAppException(
          type: AuthErrorType.expiredOtp,
          message: 'This verification code has expired. Please request a new code.',
        );
      case 'resource-exhausted':
        return AuthAppException(
          type: AuthErrorType.cooldownActive,
          retryAfterSeconds: retryAfter,
          message: e.message?.isNotEmpty == true
              ? e.message!
              : 'Too many OTP requests. Please wait before requesting another code.',
        );
      case 'failed-precondition':
        return AuthAppException(
          type: AuthErrorType.sessionExpired,
          message: e.message?.isNotEmpty == true
              ? e.message!
              : 'No active verification session found. Please request a new code.',
        );
      case 'permission-denied':
      case 'unauthenticated':
        return const AuthAppException(
          type: AuthErrorType.firebaseConfig,
          message: 'Security verification failed. Please update or restart the app and try again.',
        );
      case 'unavailable':
        return const AuthAppException(
          type: AuthErrorType.networkUnavailable,
          message: 'Verification service is currently unreachable. Please check your internet connection.',
        );
      case 'not-found':
        return const AuthAppException(
          type: AuthErrorType.firebaseConfig,
          message:
              'Email OTP service is not deployed yet. Please deploy the Firebase Cloud Functions.',
        );
      default:
        return const AuthAppException(
          type: AuthErrorType.unknown,
          message: 'Unable to complete verification right now. Please try again shortly.',
        );
    }
  }
}
