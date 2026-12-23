import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> raregisterFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await dotenv.load(fileName: '.env', isOptional: true);
  await PushNotificationService.instance.initializeFirebase();
}

class PushNotificationService {
  PushNotificationService._();

  static final instance = PushNotificationService._();

  final _openedRoutes = StreamController<String>.broadcast();
  Stream<String> get openedRoutes => _openedRoutes.stream;

  bool _firebaseReady = false;
  bool _listenersReady = false;
  SupabaseClient? _client;
  String? _userId;
  bool _enabled = true;
  String locale = 'en';

  Future<void> initializeFirebase() async {
    if (_firebaseReady) return;

    final options = _firebaseOptionsFromEnv();
    if (options == null) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }
      _firebaseReady = true;
      _configureMessageListeners();
    } catch (_) {
      // Push must not stop the app from opening if Firebase is not configured.
    }
  }

  Future<void> registerDevice({
    required SupabaseClient client,
    required String userId,
    required bool enabled,
  }) async {
    _client = client;
    _userId = userId;
    _enabled = enabled;

    await initializeFirebase();
    if (!_firebaseReady) return;

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.setAutoInitEnabled(true);
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _saveToken(token: token, enabled: enabled);
      }
    } catch (_) {
      // The app still works with internal notifications if FCM is unavailable.
    }
  }

  Future<void> setEnabled({
    required SupabaseClient client,
    required String userId,
    required bool enabled,
  }) async {
    _client = client;
    _userId = userId;
    _enabled = enabled;

    await initializeFirebase();
    if (!_firebaseReady) return;

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await _saveToken(token: token, enabled: enabled);
      }
    } catch (_) {
      // Notification preferences must never block the settings screen.
    }
  }

  Future<void> handleInitialMessage() async {
    await initializeFirebase();
    if (!_firebaseReady) return;

    try {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      final route = _routeForMessage(message);
      if (route != null) _openedRoutes.add(route);
    } catch (_) {
      // Deep links from push are best-effort.
    }
  }

  Future<void> _saveToken({
    required String token,
    required bool enabled,
  }) async {
    final client = _client;
    final userId = _userId;
    if (client == null || userId == null) return;

    await client.from('push_subscriptions').upsert(
      {
        'user_id': userId,
        'platform': Platform.isIOS ? 'ios' : 'android',
        'locale': locale,
        'device_token': token,
        'enabled': enabled,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'user_id,device_token',
    );
  }

  void _configureMessageListeners() {
    if (_listenersReady) return;
    _listenersReady = true;

    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      if (token.isEmpty) return;
      _saveToken(token: token, enabled: _enabled);
    });

    FirebaseMessaging.onMessage.listen((message) async {
      final notification = message.notification;
      if (notification == null) return;

      await LocalNotificationService.instance.show(
        id: (message.messageId?.hashCode ??
                DateTime.now().millisecondsSinceEpoch) &
            0x7fffffff,
        title: notification.title ?? 'RareGister',
        body: notification.body ?? 'Você tem uma nova notificação.',
        payload: _routeForMessage(message),
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final route = _routeForMessage(message);
      if (route != null) _openedRoutes.add(route);
    });
  }

  String? _routeForMessage(RemoteMessage? message) {
    if (message == null) return null;
    final route = message.data['route'] as String?;
    if (route != null && route.startsWith('/')) return route;

    final postId = message.data['post_id'] as String?;
    if (postId != null && postId.isNotEmpty) return '/posts/$postId';

    final userId = message.data['user_id'] as String?;
    if (userId != null && userId.isNotEmpty) return '/u/$userId';

    return '/notifications';
  }

  FirebaseOptions? _firebaseOptionsFromEnv() {
    final projectId = dotenv.maybeGet('FIREBASE_PROJECT_ID');
    final senderId = dotenv.maybeGet('FIREBASE_MESSAGING_SENDER_ID');
    final storageBucket = dotenv.maybeGet('FIREBASE_STORAGE_BUCKET');

    if (projectId == null || senderId == null) return null;

    if (Platform.isIOS) {
      final apiKey = dotenv.maybeGet('FIREBASE_IOS_API_KEY');
      final appId = dotenv.maybeGet('FIREBASE_IOS_APP_ID');
      final bundleId = dotenv.maybeGet('FIREBASE_IOS_BUNDLE_ID');
      if (apiKey == null || appId == null || bundleId == null) return null;
      return FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: senderId,
        projectId: projectId,
        storageBucket: storageBucket,
        iosBundleId: bundleId,
      );
    }

    final apiKey = dotenv.maybeGet('FIREBASE_ANDROID_API_KEY');
    final appId = dotenv.maybeGet('FIREBASE_ANDROID_APP_ID');
    if (apiKey == null || appId == null) return null;
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
      storageBucket: storageBucket,
    );
  }
}
