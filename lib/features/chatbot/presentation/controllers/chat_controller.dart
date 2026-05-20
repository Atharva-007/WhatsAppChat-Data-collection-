import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/agri_models.dart';
import '../../../farms/presentation/controllers/farm_controller.dart';
import '../../data/repository/supabase_chat_repository.dart';

final chatControllerProvider =
    AsyncNotifierProvider<ChatController, List<ChatMessageModel>>(
      ChatController.new,
    );

class ChatController extends AsyncNotifier<List<ChatMessageModel>> {
  @override
  Future<List<ChatMessageModel>> build() {
    return ref.watch(chatRepositoryProvider).history();
  }

  Future<void> send(String text, {String? imagePath}) async {
    if (text.trim().isEmpty && imagePath == null) return;
    final current = state.valueOrNull ?? const <ChatMessageModel>[];
    final local = ChatMessageModel(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      text: text,
      isFarmer: true,
      imagePath: imagePath,
      createdAt: DateTime.now(),
    );
    state = AsyncData([...current, local]);
    state = await AsyncValue.guard(() async {
      final activeFarm = ref.read(activeFarmProvider);
      await ref
          .read(chatRepositoryProvider)
          .sendMessage(
            text: text,
            imagePath: imagePath,
            farmId: activeFarm?.id,
          );
      return ref.read(chatRepositoryProvider).history();
    });
  }
}
