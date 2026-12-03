import 'auth_method.dart';
import 'auth_user.dart';

/// Represents an active OTP verification challenge returned after requesting a code.
class OtpChallenge {
  final AuthMethod method;
  final String destination; // Email address or E.164 phone number
  final String? verificationId; // Provided by Firebase Phone Auth
  final int? resendToken; // Provided by Firebase Phone Auth
  final int cooldownSeconds;
  final DateTime expiresAt;
  final AuthUser? autoVerifiedUser; // Set if Android SMS auto-retrieval completes immediately

  const OtpChallenge({
    required this.method,
    required this.destination,
    this.verificationId,
    this.resendToken,
    this.cooldownSeconds = 60,
    required this.expiresAt,
    this.autoVerifiedUser,
  });

  bool get isAutoVerified => autoVerifiedUser != null;

  OtpChallenge copyWith({
    String? verificationId,
    int? resendToken,
    int? cooldownSeconds,
    DateTime? expiresAt,
    AuthUser? autoVerifiedUser,
  }) {
    return OtpChallenge(
      method: method,
      destination: destination,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
      cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
      expiresAt: expiresAt ?? this.expiresAt,
      autoVerifiedUser: autoVerifiedUser ?? this.autoVerifiedUser,
    );
  }
}
