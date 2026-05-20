import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/analytics/presentation/screens/dashboard_screen.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/chatbot/presentation/screens/chat_screen.dart';
import '../features/farms/presentation/screens/farm_editor_screen.dart';
import '../features/farms/presentation/screens/farms_screen.dart';
import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/satellite/presentation/screens/satellite_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/weather/presentation/screens/weather_screen.dart';
import '../shared/models/agri_models.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(currentAuthSessionProvider);
  return GoRouter(
    initialLocation: AppRoutes.dashboard,
    redirect: (context, state) {
      final path = state.uri.path;
      final authenticated = session != null;
      if (!authenticated && path != AppRoutes.login) return AppRoutes.login;
      if (authenticated && path == AppRoutes.login) return AppRoutes.dashboard;
      if (path == AppRoutes.root) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(location: state.uri.path, child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.farms,
            builder: (context, state) => const FarmsScreen(),
          ),
          GoRoute(
            path: AppRoutes.chat,
            builder: (context, state) => const ChatScreen(),
          ),
          GoRoute(
            path: AppRoutes.weather,
            builder: (context, state) => const WeatherScreen(),
          ),
          GoRoute(
            path: AppRoutes.satellite,
            builder: (context, state) => const SatelliteScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.farmEditor,
        builder: (context, state) => FarmEditorScreen(
          farm: state.extra is Farm ? state.extra! as Farm : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static const _tabs = [
    AppRoutes.dashboard,
    AppRoutes.farms,
    AppRoutes.chat,
    AppRoutes.weather,
    AppRoutes.satellite,
  ];

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _tabs.indexWhere(
      (route) => location.startsWith(route),
    );
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
        onDestinationSelected: (index) => context.go(_tabs[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: 'dashboard'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            selectedIcon: const Icon(Icons.map),
            label: 'farms'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            selectedIcon: const Icon(Icons.chat_bubble),
            label: 'chat'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.cloud_outlined),
            selectedIcon: const Icon(Icons.cloud),
            label: 'weather'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.satellite_alt_outlined),
            selectedIcon: const Icon(Icons.satellite_alt),
            label: 'satellite'.tr(),
          ),
        ],
      ),
    );
  }
}
