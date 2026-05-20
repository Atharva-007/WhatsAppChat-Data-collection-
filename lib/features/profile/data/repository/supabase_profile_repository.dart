import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_providers.dart';
import '../../../../core/storage/cache_service.dart';
import '../../../../shared/models/agri_models.dart';
import '../../domain/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return SupabaseProfileRepository(
    client: ref.watch(supabaseClientProvider),
    cache: ref.watch(cacheServiceProvider),
  );
});

class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository({required this.client, required this.cache});

  final SupabaseClient client;
  final CacheService cache;

  static const _cacheKey = 'farmer_profile';

  @override
  Future<FarmerProfile?> currentProfile() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      final row = await client
          .from('farmer_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      final json = Map<String, dynamic>.from(row);
      await cache.writeJson(_cacheKey, json);
      return FarmerProfile.fromJson(json);
    } catch (_) {
      final cached = cache.readJson(_cacheKey);
      return cached == null ? null : FarmerProfile.fromJson(cached);
    }
  }

  @override
  Future<FarmerProfile> saveProfile(FarmerProfile profile) async {
    final row = await client
        .from('farmer_profiles')
        .upsert(profile.toJson())
        .select()
        .single();
    final json = Map<String, dynamic>.from(row);
    await cache.writeJson(_cacheKey, json);
    return FarmerProfile.fromJson(json);
  }
}
