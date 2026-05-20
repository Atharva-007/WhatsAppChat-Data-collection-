import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/agri_models.dart';
import '../../../advisory/data/repository/supabase_advisory_repository.dart';
import '../../../farms/data/repository/supabase_farm_repository.dart';
import '../../../notifications/data/repository/supabase_farmer_notification_repository.dart';
import '../../../satellite/data/repository/supabase_satellite_repository.dart';
import '../../../weather/data/repository/supabase_weather_repository.dart';

final dashboardProvider = FutureProvider<DashboardSnapshot>((ref) async {
  final farms = await ref.watch(farmRepositoryProvider).listFarms();
  final activeFarm = farms.isEmpty
      ? null
      : farms.firstWhere((farm) => farm.isActive, orElse: () => farms.first);
  final farmId = activeFarm?.id;
  final weather = await ref
      .watch(weatherRepositoryProvider)
      .currentWeather(farmId: farmId);
  final advisories = await ref
      .watch(advisoryRepositoryProvider)
      .latestAdvisories(farmId: farmId);
  final satellite = await ref
      .watch(satelliteRepositoryProvider)
      .latestInsight(farmId: farmId);
  final notifications = await ref
      .watch(farmerNotificationRepositoryProvider)
      .latestNotifications();

  return DashboardSnapshot(
    farms: farms,
    weather: weather,
    advisories: advisories,
    satellite: satellite,
    notifications: notifications,
  );
});
