import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/app_state_providers.dart';
import '../../../../shared/widgets/app_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr())),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.translate_outlined),
                    title: Text('language'.tr()),
                    subtitle: const Text('English, हिंदी, मराठी'),
                  ),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('English')),
                      ButtonSegment(value: 'hi', label: Text('हिंदी')),
                      ButtonSegment(value: 'mr', label: Text('मराठी')),
                    ],
                    selected: {context.locale.languageCode},
                    onSelectionChanged: (value) {
                      context.setLocale(Locale(value.first));
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.dark_mode_outlined),
                    title: Text('theme'.tr()),
                    subtitle: Text(themeMode.name),
                  ),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (value) {
                      ref.read(themeModeProvider.notifier).state = value.first;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: SwitchListTile(
                value: true,
                onChanged: (_) {},
                secondary: const Icon(Icons.notifications_active_outlined),
                title: const Text('Push notifications'),
                subtitle: const Text('Weather, advisory, and satellite alerts'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
