import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/agri_models.dart';
import '../../../farms/presentation/controllers/farm_controller.dart';
import '../../data/repository/supabase_weather_repository.dart';

final weatherProvider = FutureProvider<WeatherSummary>((ref) {
  final activeFarm = ref.watch(activeFarmProvider);
  return ref
      .watch(weatherRepositoryProvider)
      .currentWeather(farmId: activeFarm?.id);
});
