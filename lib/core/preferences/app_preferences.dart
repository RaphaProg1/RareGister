import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appPreferencesProvider =
    StateNotifierProvider<AppPreferencesController, AppPreferences>((ref) {
  return AppPreferencesController()..load();
});

class AppPreferences {
  const AppPreferences({
    required this.notificationsEnabled,
    required this.locationPrivacyEnabled,
  });

  final bool notificationsEnabled;
  final bool locationPrivacyEnabled;

  AppPreferences copyWith({
    bool? notificationsEnabled,
    bool? locationPrivacyEnabled,
  }) {
    return AppPreferences(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      locationPrivacyEnabled:
          locationPrivacyEnabled ?? this.locationPrivacyEnabled,
    );
  }
}

class AppPreferencesController extends StateNotifier<AppPreferences> {
  AppPreferencesController()
      : super(
          const AppPreferences(
            notificationsEnabled: true,
            locationPrivacyEnabled: true,
          ),
        );

  static const notificationsKey = 'notifications_enabled';
  static const locationPrivacyKey = 'location_privacy_enabled';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppPreferences(
      notificationsEnabled: prefs.getBool(notificationsKey) ?? true,
      locationPrivacyEnabled: prefs.getBool(locationPrivacyKey) ?? true,
    );
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(notificationsKey, enabled);
  }

  Future<void> setLocationPrivacyEnabled(bool enabled) async {
    state = state.copyWith(locationPrivacyEnabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(locationPrivacyKey, enabled);
  }
}
