import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_providers.dart';
import '../../../../core/storage/cache_service.dart';
import '../../../../shared/models/agri_models.dart';
import '../../domain/repositories/satellite_repository.dart';

final satelliteRepositoryProvider = Provider<SatelliteRepository>((ref) {
  return SupabaseSatelliteRepository(
    client: ref.watch(supabaseClientProvider),
    cache: ref.watch(cacheServiceProvider),
  );
});

class SupabaseSatelliteRepository implements SatelliteRepository {
  const SupabaseSatelliteRepository({
    required this.client,
    required this.cache,
  });

  final SupabaseClient client;
  final CacheService cache;

  static const _cacheKey = 'satellite_insight';

  @override
  Future<SatelliteInsight> latestInsight({String? farmId}) async {
    try {
      if (farmId == null) return _fallback();
      final row = await client
          .from('satellite_insights')
          .select()
          .eq('farm_id', farmId)
          .order('captured_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (row == null) return _fallback();
      final json = Map<String, dynamic>.from(row);
      await cache.writeJson(_cacheKey, json);
      return _mapInsight(json);
    } catch (_) {
      final cached = cache.readJson(_cacheKey);
      return cached == null ? _fallback() : _mapInsight(cached);
    }
  }

  SatelliteInsight _mapInsight(Map<String, dynamic> row) {
    return SatelliteInsight(
      ndvi: (row['ndvi'] as num? ?? 0.62).toDouble(),
      vegetationScore: row['vegetation_score'] as int? ?? 74,
      moistureScore: row['moisture_score'] as int? ?? 61,
      stressLabel: row['stress_label'] as String? ?? 'Normal',
      samples: (row['samples'] as List? ?? const [0.48, 0.55, 0.6, 0.62])
          .map((item) => (item as num).toDouble())
          .toList(growable: false),
    );
  }

  SatelliteInsight _fallback() {
    return const SatelliteInsight(
      ndvi: 0.62,
      vegetationScore: 74,
      moistureScore: 61,
      stressLabel: 'Moderate watch',
      samples: [0.42, 0.48, 0.55, 0.6, 0.62],
    );
  }
}
