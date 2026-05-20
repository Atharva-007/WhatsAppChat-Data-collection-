import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthDataSource {
  const SupabaseAuthDataSource(this.client);

  final SupabaseClient client;

  Session? get currentSession => client.auth.currentSession;

  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  Future<void> sendOtp(String phone) {
    return client.auth.signInWithOtp(phone: phone);
  }

  Future<AuthResponse> verifyOtp({required String phone, required String otp}) {
    return client.auth.verifyOTP(phone: phone, token: otp, type: OtpType.sms);
  }

  Future<void> logout() => client.auth.signOut();
}
