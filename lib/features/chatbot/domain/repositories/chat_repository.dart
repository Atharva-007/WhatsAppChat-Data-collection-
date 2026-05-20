import '../../../../shared/models/agri_models.dart';

abstract interface class ChatRepository {
  Future<List<ChatMessageModel>> history();
  Future<ChatMessageModel> sendMessage({
    required String text,
    String? farmId,
    String? imagePath,
  });
}
