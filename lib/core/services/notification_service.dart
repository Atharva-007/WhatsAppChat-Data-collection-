import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw StateError('NotificationService must be overridden during bootstrap.');
});

class NotificationService {
  NotificationService({this.enabled = true});

  final bool enabled;
  FirebaseMessaging? _messaging;
  FlutterLocalNotificationsPlugin? _localNotifications;

  FirebaseMessaging get _messagingInstance {
    return _messaging ??= FirebaseMessaging.instance;
  }

  FlutterLocalNotificationsPlugin get _localNotificationsInstance {
    return _localNotifications ??= FlutterLocalNotificationsPlugin();
  }

  Future<void> init() async {
    if (!enabled) return;

    final messaging = _messagingInstance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    await _localNotificationsInstance.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      showLocalNotification(
        id: notification.hashCode,
        title: notification.title ?? 'Kisan AI',
        body: notification.body ?? '',
      );
    });
  }

  Future<String?> getToken() {
    if (!enabled) return Future.value();
    return _messagingInstance.getToken();
  }

  Future<void> subscribeToTopic(String topic) {
    if (!enabled) return Future.value();
    return _messagingInstance.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) {
    if (!enabled) return Future.value();
    return _messagingInstance.unsubscribeFromTopic(topic);
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
  }) {
    if (!enabled) return Future.value();
    return _localNotificationsInstance.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'farmer_alerts',
          'Farmer alerts',
          channelDescription: 'Weather, advisory, and farm alerts',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
