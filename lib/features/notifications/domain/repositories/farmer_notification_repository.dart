import '../../../../shared/models/agri_models.dart';

abstract interface class FarmerNotificationRepository {
  Future<List<FarmerNotification>> latestNotifications();
  Future<void> markRead(String notificationId);
}
