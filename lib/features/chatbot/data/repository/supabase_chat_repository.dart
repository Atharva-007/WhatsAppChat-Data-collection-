import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_providers.dart';
import '../../../../core/storage/cache_service.dart';
import '../../../../shared/models/agri_models.dart';
import '../../domain/repositories/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return SupabaseChatRepository(
    client: ref.watch(supabaseClientProvider),
    cache: ref.watch(cacheServiceProvider),
  );
});

class SupabaseChatRepository implements ChatRepository {
  const SupabaseChatRepository({required this.client, required this.cache});

  final SupabaseClient client;
  final CacheService cache;

  static const _cacheKey = 'chat_history';

  @override
  Future<List<ChatMessageModel>> history() async {
    final farmerId = client.auth.currentUser?.id;
    if (farmerId == null) return const [];
    try {
      final rows = await client
          .from('chat_messages')
          .select()
          .eq('farmer_id', farmerId)
          .order('created_at', ascending: true)
          .limit(100);
      final jsonRows = rows
          .map((row) => Map<String, dynamic>.from(row))
          .toList(growable: false);
      await cache.writeList(_cacheKey, jsonRows);
      return jsonRows.map(_mapMessage).toList(growable: false);
    } catch (_) {
      return cache.readList(_cacheKey).map(_mapMessage).toList();
    }
  }

  @override
  Future<ChatMessageModel> sendMessage({
    required String text,
    String? farmId,
    String? imagePath,
  }) async {
    final farmerId = client.auth.currentUser?.id;
    if (farmerId == null) {
      throw StateError('No active Supabase session.');
    }
    await client.from('chat_messages').insert({
      'farmer_id': farmerId,
      'farm_id': farmId,
      'role': 'farmer',
      'content': text,
      'image_path': imagePath,
    });

    final assistantText =
        'I have noted your question. The AI advisory service can use this farm context once the model endpoint is connected.';
    final row = await client
        .from('chat_messages')
        .insert({
          'farmer_id': farmerId,
          'farm_id': farmId,
          'role': 'assistant',
          'content': assistantText,
        })
        .select()
        .single();
    await history();
    return _mapMessage(Map<String, dynamic>.from(row));
  }

  ChatMessageModel _mapMessage(Map<String, dynamic> row) {
    return ChatMessageModel(
      id: row['id'] as String,
      text: row['content'] as String? ?? '',
      isFarmer: row['role'] == 'farmer',
      imagePath: row['image_path'] as String?,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
