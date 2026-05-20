import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/supabase_providers.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasource/supabase_auth_datasource.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(
    SupabaseAuthDataSource(ref.watch(supabaseClientProvider)),
  );
});

class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this.dataSource);

  final SupabaseAuthDataSource dataSource;

  @override
  AuthSession? currentSession() {
    final session = dataSource.currentSession;
    return session == null ? null : _mapSession(session);
  }

  @override
  Stream<AuthSession?> authStateChanges() {
    return dataSource.authStateChanges.map((event) {
      final session = event.session;
      return session == null ? null : _mapSession(session);
    });
  }

  @override
  Future<void> sendOtp(String phone) async {
    try {
      await dataSource.sendOtp(_normalizePhone(phone));
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    }
  }

  @override
  Future<AuthSession> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final response = await dataSource.verifyOtp(
        phone: _normalizePhone(phone),
        otp: otp.trim(),
      );
      final session = response.session;
      if (session == null) {
        throw const AuthFailureException('Invalid OTP. Please try again.');
      }
      return _mapSession(session);
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    }
  }

  @override
  Future<void> logout() => dataSource.logout();

  AuthSession _mapSession(Session session) {
    return AuthSession(
      userId: session.user.id,
      phone: session.user.phone ?? '',
      accessToken: session.accessToken,
    );
  }

  String _normalizePhone(String phone) {
    final trimmed = phone.trim().replaceAll(' ', '');
    if (trimmed.startsWith('+')) return trimmed;
    return '+91$trimmed';
  }

  AuthFailureException _mapAuthException(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('unsupported phone provider')) {
      return const AuthFailureException(
        'Phone OTP is not enabled for this Supabase project. Enable Phone Auth and configure an SMS provider in the Supabase dashboard.',
        code: 'auth_phone_provider_disabled',
      );
    }

    return AuthFailureException(error.message, code: error.statusCode);
  }
}
