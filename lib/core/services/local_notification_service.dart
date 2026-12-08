import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  LocalNotificationService._();

  static final instance = LocalNotificationService._();
  static const _channelId = 'raregister_social';
  static const _channelName = 'RareGister social';
  static const _channelDescription =
      'Curtidas, comentários, seguidores e novidades do RareGister.';

  final _plugin = FlutterLocalNotificationsPlugin();
  final _payloads = StreamController<String>.broadcast();

  Stream<String> get payloads => _payloads.stream;

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@drawable/ic_launcher');
    const darwin = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: darwin);
    try {
      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.startsWith('/')) {
            _payloads.add(payload);
          }
        },
      );
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
      await requestPermissions();
    } catch (_) {
      // Notification setup should never block the app from starting.
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const android = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.social,
      visibility: NotificationVisibility.public,
    );
    const darwin = DarwinNotificationDetails();
    const details = NotificationDetails(android: android, iOS: darwin);
    try {
      await _plugin.show(id, title, body, details, payload: payload);
    } catch (_) {
      // Local notifications are helpful, but app flows must keep working.
    }
  }

  Future<void> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }
}
