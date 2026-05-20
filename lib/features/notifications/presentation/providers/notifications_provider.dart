import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/agri_models.dart';
import '../../data/repository/supabase_farmer_notification_repository.dart';

final notificationsProvider = FutureProvider<List<FarmerNotification>>((ref) {
  return ref.watch(farmerNotificationRepositoryProvider).latestNotifications();
});
