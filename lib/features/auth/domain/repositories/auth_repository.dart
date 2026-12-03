import '../entities/auth_user.dart';
import '../entities/otp_challenge.dart';

/// Contract for authentication operations decoupled from Firebase SDK specifics.
abstract class AuthRepository {
  Stream<AuthUser?> get authStateChanges;
  AuthUser? get currentUser;

  Future<OtpChallenge> sendEmailOtp({required String email});

  Future<AuthUser> verifyEmailOtp({
    required String email,
    required String otp,
  });

  Future<OtpChallenge> sendPhoneOtp({
    required String phoneNumber,
    int? forceResendingToken,
  });

  Future<AuthUser> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
  });

  Future<void> signOut();
}
