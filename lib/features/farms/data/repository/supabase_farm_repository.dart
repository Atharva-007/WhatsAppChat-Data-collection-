import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_providers.dart';
import '../../../../core/storage/cache_service.dart';
import '../../../../shared/models/agri_models.dart';
import '../../domain/repositories/farm_repository.dart';

final farmRepositoryProvider = Provider<FarmRepository>((ref) {
  return SupabaseFarmRepository(
    client: ref.watch(supabaseClientProvider),
    cache: ref.watch(cacheServiceProvider),
  );
});

class SupabaseFarmRepository implements FarmRepository {
  const SupabaseFarmRepository({required this.client, required this.cache});

  final SupabaseClient client;
  final CacheService cache;

  static const _cacheKey = 'farms';

  @override
  Future<List<Farm>> listFarms() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return const [];

    try {
      final rows = await client
          .from('farms')
          .select()
          .eq('owner_id', userId)
          .order('is_active', ascending: false)
          .order('updated_at', ascending: false);
      final jsonRows = rows
          .map((row) => Map<String, dynamic>.from(row))
          .toList(growable: false);
      await cache.writeList(_cacheKey, jsonRows);
      return jsonRows.map(Farm.fromJson).toList(growable: false);
    } catch (_) {
      return cache.readList(_cacheKey).map(Farm.fromJson).toList();
    }
  }

  @override
  Stream<List<Farm>> watchFarms() {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return Stream.value(const []);
    return client
        .from('farms')
        .stream(primaryKey: ['id'])
        .eq('owner_id', userId)
        .map((rows) {
          final farms = rows.map(Farm.fromJson).toList(growable: false);
          cache.writeList(
            _cacheKey,
            farms.map((farm) => farm.toJson()).toList(growable: false),
          );
          return farms;
        });
  }

  @override
  Future<Farm> saveFarm(Farm farm) async {
    final payload = farm.toJson();
    if (farm.id.isEmpty) {
      payload.remove('id');
    }
    final row = await client.from('farms').upsert(payload).select().single();
    final saved = Farm.fromJson(Map<String, dynamic>.from(row));
    await listFarms();
    return saved;
  }

  @override
  Future<void> deleteFarm(String farmId) async {
    await client.from('farms').delete().eq('id', farmId);
    await listFarms();
  }

  @override
  Future<void> switchActiveFarm(String farmId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return;
    await client
        .from('farms')
        .update({'is_active': false})
        .eq('owner_id', userId);
    await client.from('farms').update({'is_active': true}).eq('id', farmId);
    await listFarms();
  }
}
