import '../../domain/entities/auth_user.dart';
import '../../domain/entities/otp_challenge.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl({FirebaseAuthRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? FirebaseAuthRemoteDataSource();

  @override
  Stream<AuthUser?> get authStateChanges => _remoteDataSource.authStateChanges;

  @override
  AuthUser? get currentUser => _remoteDataSource.currentUser;

  @override
  Future<OtpChallenge> sendEmailOtp({required String email}) {
    return _remoteDataSource.sendEmailOtp(email: email);
  }

  @override
  Future<AuthUser> verifyEmailOtp({
    required String email,
    required String otp,
  }) {
    return _remoteDataSource.verifyEmailOtp(email: email, otp: otp);
  }

  @override
  Future<OtpChallenge> sendPhoneOtp({
    required String phoneNumber,
    int? forceResendingToken,
  }) {
    return _remoteDataSource.sendPhoneOtp(
      phoneNumber: phoneNumber,
      forceResendingToken: forceResendingToken,
    );
  }

  @override
  Future<AuthUser> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
  }) {
    return _remoteDataSource.verifyPhoneOtp(
      verificationId: verificationId,
      smsCode: smsCode,
    );
  }

  @override
  Future<void> signOut() {
    return _remoteDataSource.signOut();
  }
}
