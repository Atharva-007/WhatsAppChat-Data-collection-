import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../routes/app_routes.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final form = state.valueOrNull ?? const AuthFormState();
    final loading = state.isLoading;
    final config = ref.watch(appConfigProvider);
    final supabaseReady = config.isSupabaseConfigured;

    ref.listen(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (error, stackTrace) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(_authErrorMessage(error))));
        },
      );
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.agriculture_outlined,
                    size: 52,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'app_name'.tr(),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'auth_subtitle'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  if (!supabaseReady) ...[
                    AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Set SUPABASE_ANON_KEY in .env to enable OTP login.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          enabled: !form.otpSent,
                          decoration: InputDecoration(
                            labelText: 'mobile_number'.tr(),
                            prefixText: '+91 ',
                          ),
                        ),
                        if (form.otpSent) ...[
                          const SizedBox(height: 16),
                          TextField(
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            decoration: InputDecoration(labelText: 'otp'.tr()),
                          ),
                        ],
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: form.otpSent
                              ? 'verify_otp'.tr()
                              : 'send_otp'.tr(),
                          icon: form.otpSent
                              ? Icons.verified_user_outlined
                              : Icons.sms_outlined,
                          isLoading: loading,
                          onPressed: supabaseReady
                              ? () async {
                                  if (form.otpSent) {
                                    await ref
                                        .read(authControllerProvider.notifier)
                                        .verifyOtp(_otpController.text);
                                    if (context.mounted) {
                                      context.go(AppRoutes.onboarding);
                                    }
                                    return;
                                  }
                                  await ref
                                      .read(authControllerProvider.notifier)
                                      .sendOtp(_phoneController.text);
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _authErrorMessage(Object error) {
    if (error is AppException) return error.message;
    return error.toString();
  }
}
