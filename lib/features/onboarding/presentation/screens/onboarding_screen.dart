import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../routes/app_routes.dart';
import '../../../../shared/models/agri_models.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../profile/data/repository/supabase_profile_repository.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _name = TextEditingController();
  final _district = TextEditingController();
  final _state = TextEditingController(text: 'Maharashtra');
  var _language = 'en';
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _district.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('onboarding_title'.tr())),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Full name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _district,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'District'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _state,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(labelText: 'State'),
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('English')),
                        ButtonSegment(value: 'hi', label: Text('हिंदी')),
                        ButtonSegment(value: 'mr', label: Text('मराठी')),
                      ],
                      selected: {_language},
                      onSelectionChanged: (value) {
                        setState(() => _language = value.first);
                        context.setLocale(Locale(value.first));
                      },
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'save'.tr(),
                      icon: Icons.check_circle_outline,
                      isLoading: _saving,
                      onPressed: _saveProfile,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .saveProfile(
            FarmerProfile(
              id: user.id,
              fullName: _name.text.trim(),
              phone: user.phone ?? '',
              languageCode: _language,
              district: _district.text.trim(),
              state: _state.text.trim(),
            ),
          );
      if (mounted) context.go(AppRoutes.dashboard);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
