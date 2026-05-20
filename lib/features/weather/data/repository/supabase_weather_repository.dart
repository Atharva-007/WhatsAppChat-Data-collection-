import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_providers.dart';
import '../../../../core/storage/cache_service.dart';
import '../../../../shared/models/agri_models.dart';
import '../../domain/repositories/weather_repository.dart';

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return SupabaseWeatherRepository(
    client: ref.watch(supabaseClientProvider),
    cache: ref.watch(cacheServiceProvider),
  );
});

class SupabaseWeatherRepository implements WeatherRepository {
  const SupabaseWeatherRepository({required this.client, required this.cache});

  final SupabaseClient client;
  final CacheService cache;

  static const _cacheKey = 'weather_summary';

  @override
  Future<WeatherSummary> currentWeather({String? farmId}) async {
    try {
      if (farmId == null) return _fallback();
      final row = await client
          .from('weather_snapshots')
          .select()
          .eq('farm_id', farmId)
          .order('captured_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (row == null) return _fallback();
      final json = Map<String, dynamic>.from(row);
      await cache.writeJson(_cacheKey, json);
      return _mapWeather(json);
    } catch (_) {
      final cached = cache.readJson(_cacheKey);
      return cached == null ? _fallback() : _mapWeather(cached);
    }
  }

  WeatherSummary _mapWeather(Map<String, dynamic> row) {
    final forecastJson = (row['forecast'] as List? ?? const []);
    return WeatherSummary(
      temperatureC: (row['temperature_c'] as num? ?? 28).toDouble(),
      condition: row['condition'] as String? ?? 'Partly cloudy',
      rainChance: (row['rain_chance'] as num? ?? 0.2).toDouble(),
      humidity: row['humidity'] as int? ?? 65,
      windKmph: (row['wind_kmph'] as num? ?? 8).toDouble(),
      alerts: (row['alerts'] as List? ?? const []).cast<String>(),
      forecast: forecastJson
          .map((item) {
            final json = Map<String, dynamic>.from(item as Map);
            return ForecastDay(
              day: json['day'] as String? ?? '',
              highC: (json['high_c'] as num? ?? 30).toDouble(),
              lowC: (json['low_c'] as num? ?? 22).toDouble(),
              rainChance: (json['rain_chance'] as num? ?? 0).toDouble(),
            );
          })
          .toList(growable: false),
    );
  }

  WeatherSummary _fallback() {
    return const WeatherSummary(
      temperatureC: 29,
      condition: 'Partly cloudy',
      rainChance: 0.34,
      humidity: 68,
      windKmph: 9,
      alerts: ['Rain possible after evening'],
      forecast: [
        ForecastDay(day: 'Mon', highC: 31, lowC: 23, rainChance: 0.2),
        ForecastDay(day: 'Tue', highC: 30, lowC: 22, rainChance: 0.4),
        ForecastDay(day: 'Wed', highC: 29, lowC: 22, rainChance: 0.5),
        ForecastDay(day: 'Thu', highC: 32, lowC: 24, rainChance: 0.1),
        ForecastDay(day: 'Fri', highC: 33, lowC: 24, rainChance: 0.1),
        ForecastDay(day: 'Sat', highC: 31, lowC: 23, rainChance: 0.3),
        ForecastDay(day: 'Sun', highC: 30, lowC: 23, rainChance: 0.4),
      ],
    );
  }
}
