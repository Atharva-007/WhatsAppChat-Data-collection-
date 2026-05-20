import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/auth_session.dart';
import '../../data/repository/supabase_auth_repository.dart';

final authSessionProvider = StreamProvider<AuthSession?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

final currentAuthSessionProvider = Provider<AuthSession?>((ref) {
  final streamValue = ref.watch(authSessionProvider);
  return streamValue.valueOrNull ??
      ref.watch(authRepositoryProvider).currentSession();
});

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthFormState>(AuthController.new);

class AuthController extends AsyncNotifier<AuthFormState> {
  @override
  Future<AuthFormState> build() async {
    return const AuthFormState();
  }

  Future<void> sendOtp(String phone) async {
    state = const AsyncLoading<AuthFormState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).sendOtp(phone);
      return AuthFormState(phone: phone, otpSent: true);
    });
  }

  Future<AuthSession> verifyOtp(String otp) async {
    final current = state.valueOrNull ?? const AuthFormState();
    state = const AsyncLoading<AuthFormState>().copyWithPrevious(state);
    final session = await ref
        .read(authRepositoryProvider)
        .verifyOtp(phone: current.phone, otp: otp);
    state = AsyncData(current.copyWith(verified: true));
    return session;
  }

  Future<void> logout() => ref.read(authRepositoryProvider).logout();
}

class AuthFormState {
  const AuthFormState({
    this.phone = '',
    this.otpSent = false,
    this.verified = false,
  });

  final String phone;
  final bool otpSent;
  final bool verified;

  AuthFormState copyWith({String? phone, bool? otpSent, bool? verified}) {
    return AuthFormState(
      phone: phone ?? this.phone,
      otpSent: otpSent ?? this.otpSent,
      verified: verified ?? this.verified,
    );
  }
}
