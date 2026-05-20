import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_providers.dart';
import '../../../../core/storage/cache_service.dart';
import '../../../../shared/models/agri_models.dart';
import '../../domain/repositories/advisory_repository.dart';

final advisoryRepositoryProvider = Provider<AdvisoryRepository>((ref) {
  return SupabaseAdvisoryRepository(
    client: ref.watch(supabaseClientProvider),
    cache: ref.watch(cacheServiceProvider),
  );
});

class SupabaseAdvisoryRepository implements AdvisoryRepository {
  const SupabaseAdvisoryRepository({required this.client, required this.cache});

  final SupabaseClient client;
  final CacheService cache;

  static const _cacheKey = 'advisories';

  @override
  Future<List<AdvisoryCardModel>> latestAdvisories({String? farmId}) async {
    final farmerId = client.auth.currentUser?.id;
    if (farmerId == null) return const [];
    try {
      dynamic query = client
          .from('advisories')
          .select()
          .eq('farmer_id', farmerId);
      if (farmId != null) {
        query = query.eq('farm_id', farmId);
      }
      final rows = await query.order('created_at', ascending: false).limit(10);
      final jsonRows = rows
          .map((row) => Map<String, dynamic>.from(row))
          .toList(growable: false);
      await cache.writeList(_cacheKey, jsonRows);
      return jsonRows.map(_mapAdvisory).toList(growable: false);
    } catch (_) {
      final cached = cache.readList(_cacheKey);
      if (cached.isNotEmpty) return cached.map(_mapAdvisory).toList();
      return const [
        AdvisoryCardModel(
          id: 'mock-irrigation',
          title: 'Irrigation window',
          body: 'Light irrigation is recommended in the next 24 hours.',
          priority: 2,
          category: 'irrigation',
        ),
      ];
    }
  }

  AdvisoryCardModel _mapAdvisory(Map<String, dynamic> row) {
    final priority = switch (row['priority'] as String? ?? 'medium') {
      'critical' => 4,
      'high' => 3,
      'low' => 1,
      _ => 2,
    };
    return AdvisoryCardModel(
      id: row['id'] as String,
      title: row['title'] as String? ?? '',
      body: row['body'] as String? ?? '',
      priority: priority,
      category: row['category'] as String? ?? 'general',
    );
  }
}
