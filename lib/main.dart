import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'app/raregister_app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/languages.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env', isOptional: true);
  await PushNotificationService.instance.initializeFirebase();
  FirebaseMessaging.onBackgroundMessage(
    raregisterFirebaseMessagingBackgroundHandler,
  );
  await SupabaseService.initialize();
  await LocalNotificationService.instance.initialize();

  final preferences = await SharedPreferences.getInstance();
  runApp(ProviderScope(
      overrides: [languageStore.overrideWithValue(preferences)],
      child: const RareGisterApp()));
}
