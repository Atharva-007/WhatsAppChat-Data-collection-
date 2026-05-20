import '../entities/auth_session.dart';

abstract interface class AuthRepository {
  AuthSession? currentSession();
  Stream<AuthSession?> authStateChanges();
  Future<void> sendOtp(String phone);
  Future<AuthSession> verifyOtp({required String phone, required String otp});
  Future<void> logout();
}
