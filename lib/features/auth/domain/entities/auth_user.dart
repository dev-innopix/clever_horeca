import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'auth_method.dart';

class AuthUser {
  final String uid;
  final String? email;
  final String? phoneNumber;
  final String? displayName;
  final String? photoUrl;
  final bool isEmailVerified;
  final AuthMethod authMethod;
  final DateTime? lastSignInTime;

  const AuthUser({
    required this.uid,
    this.email,
    this.phoneNumber,
    this.displayName,
    this.photoUrl,
    this.isEmailVerified = false,
    this.authMethod = AuthMethod.email,
    this.lastSignInTime,
  });

  factory AuthUser.fromFirebaseUser(fb.User user) {
    final hasPhone = user.phoneNumber != null && user.phoneNumber!.isNotEmpty;
    return AuthUser(
      uid: user.uid,
      email: user.email,
      phoneNumber: user.phoneNumber,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      isEmailVerified: user.emailVerified,
      authMethod: hasPhone ? AuthMethod.phone : AuthMethod.email,
      lastSignInTime: user.metadata.lastSignInTime,
    );
  }

  String get primaryIdentifier =>
      (email != null && email!.isNotEmpty)
          ? email!
          : (phoneNumber ?? 'Authenticated User');
}
