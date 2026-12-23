import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../l10n/languages.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/services/local_notification_service.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../auth/data/auth_providers.dart';
import '../../profile/data/profile_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(themeModeProvider) == ThemeMode.dark;
    final preferences = ref.watch(appPreferencesProvider);
    final viewer = ref.watch(currentUserProvider);
    final profile = ref.watch(myProfileProvider).valueOrNull;
    final isAdmin = profile?.isAdmin == true ||
        AppConstants.isLocalAdmin(userId: viewer?.id, email: viewer?.email);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settings),
        actions: const [FeedHomeButton()],
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(context.l10n.language),
            onTap: () => context.push('/settings/language'),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(context.l10n.editProfile),
            onTap: () => context.push('/edit-profile'),
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_border),
            title: Text(context.l10n.saved),
            onTap: () => context.push('/saved'),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_customize_outlined),
            title: Text(context.l10n.hub),
            subtitle: Text(context.l10n.hubInfo),
            onTap: () => context.push('/central'),
          ),
          ListTile(
            leading: const Icon(Icons.event_available_outlined),
            title: Text(context.l10n.events),
            subtitle: Text(context.l10n.eventInfo),
            onTap: () => context.push('/events'),
          ),
          ListTile(
            leading: const Icon(Icons.campaign_outlined),
            title: Text(context.l10n.adsBoosts),
            subtitle: Text(context.l10n.freeNow),
            onTap: () => context.push('/boosts'),
          ),
          if (isAdmin)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: Text(context.l10n.adminPanel),
              subtitle: Text(context.l10n.adminInfo),
              onTap: () => context.push('/admin'),
            ),
          ListTile(
            leading: const Icon(Icons.emoji_events_outlined),
            title: Text(context.l10n.monthlyHighlights),
            subtitle: Text(context.l10n.monthlyInfo),
            onTap: () => context.push('/monthly-highlights'),
          ),
          SwitchListTile(
            value: darkMode,
            onChanged: (value) =>
                ref.read(themeModeProvider.notifier).setDark(value),
            title: Text(context.l10n.darkMode),
            subtitle:
                Text(darkMode ? 'Modo escuro ativo.' : context.l10n.lightOn),
          ),
          SwitchListTile(
            value: preferences.locationPrivacyEnabled,
            onChanged: (value) => ref
                .read(appPreferencesProvider.notifier)
                .setLocationPrivacyEnabled(value),
            title: Text(context.l10n.locationPrivacy),
            subtitle: Text(
              preferences.locationPrivacyEnabled
                  ? context.l10n.approxOnly
                  : context.l10n.locationOff,
            ),
          ),
          SwitchListTile(
            value: preferences.notificationsEnabled,
            onChanged: (value) async {
              await ref
                  .read(appPreferencesProvider.notifier)
                  .setNotificationsEnabled(value);
              if (value) {
                await LocalNotificationService.instance.requestPermissions();
              }
            },
            title: Text(context.l10n.deviceAlerts),
            subtitle: Text(
              preferences.notificationsEnabled
                  ? context.l10n.alertsOn
                  : context.l10n.alertsOff,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: Text(context.l10n.clearCache),
            onTap: () => PaintingBinding.instance.imageCache.clear(),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(context.l10n.terms),
            onTap: () => context.push('/terms'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(context.l10n.privacy),
            onTap: () => context.push('/privacy'),
          ),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: Text(context.l10n.logout),
            onTap: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined),
            title: Text(context.l10n.deleteAccount),
            subtitle: Text(
              context.l10n.deleteAccountInfo,
            ),
          ),
        ],
      ),
    );
  }
}
