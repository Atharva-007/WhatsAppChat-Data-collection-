import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_providers.dart';
import '../../../../core/storage/cache_service.dart';
import '../../../../shared/models/agri_models.dart';
import '../../domain/repositories/farmer_notification_repository.dart';

final farmerNotificationRepositoryProvider =
    Provider<FarmerNotificationRepository>((ref) {
      return SupabaseFarmerNotificationRepository(
        client: ref.watch(supabaseClientProvider),
        cache: ref.watch(cacheServiceProvider),
      );
    });

class SupabaseFarmerNotificationRepository
    implements FarmerNotificationRepository {
  const SupabaseFarmerNotificationRepository({
    required this.client,
    required this.cache,
  });

  final SupabaseClient client;
  final CacheService cache;

  static const _cacheKey = 'farmer_notifications';

  @override
  Future<List<FarmerNotification>> latestNotifications() async {
    final farmerId = client.auth.currentUser?.id;
    if (farmerId == null) return const [];
    try {
      final rows = await client
          .from('farmer_notifications')
          .select()
          .eq('farmer_id', farmerId)
          .order('created_at', ascending: false)
          .limit(20);
      final jsonRows = rows
          .map((row) => Map<String, dynamic>.from(row))
          .toList(growable: false);
      await cache.writeList(_cacheKey, jsonRows);
      return jsonRows.map(_mapNotification).toList(growable: false);
    } catch (_) {
      return cache.readList(_cacheKey).map(_mapNotification).toList();
    }
  }

  @override
  Future<void> markRead(String notificationId) {
    return client
        .from('farmer_notifications')
        .update({'read_at': DateTime.now().toIso8601String()})
        .eq('id', notificationId);
  }

  FarmerNotification _mapNotification(Map<String, dynamic> row) {
    return FarmerNotification(
      id: row['id'] as String,
      title: row['title'] as String? ?? '',
      body: row['body'] as String? ?? '',
      route: row['route'] as String? ?? '/',
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now(),
      read: row['read_at'] != null,
    );
  }
}
