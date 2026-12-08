import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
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
        title: const Text('Configurações'),
        actions: const [FeedHomeButton()],
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Editar perfil'),
            onTap: () => context.push('/edit-profile'),
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_border),
            title: const Text('Publicações salvas'),
            onTap: () => context.push('/saved'),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_customize_outlined),
            title: const Text('Central RareGister'),
            subtitle: const Text('Novidades, guia rápido e status do app.'),
            onTap: () => context.push('/central'),
          ),
          ListTile(
            leading: const Icon(Icons.event_available_outlined),
            title: const Text('Eventos'),
            subtitle: const Text('Criar e descobrir encontros automotivos.'),
            onTap: () => context.push('/events'),
          ),
          ListTile(
            leading: const Icon(Icons.campaign_outlined),
            title: const Text('Anúncios e turbinamentos'),
            subtitle: const Text('Gratuito por enquanto.'),
            onTap: () => context.push('/boosts'),
          ),
          if (isAdmin)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('Painel de admin'),
              subtitle: const Text('Status, atalhos e moderação do app.'),
              onTap: () => context.push('/admin'),
            ),
          ListTile(
            leading: const Icon(Icons.emoji_events_outlined),
            title: const Text('Destaques do mês'),
            subtitle:
                const Text('Carros mais curtidos agora e no mês passado.'),
            onTap: () => context.push('/monthly-highlights'),
          ),
          SwitchListTile(
            value: darkMode,
            onChanged: (value) =>
                ref.read(themeModeProvider.notifier).setDark(value),
            title: const Text('Tema escuro'),
            subtitle:
                Text(darkMode ? 'Modo escuro ativo.' : 'Modo claro ativo.'),
          ),
          SwitchListTile(
            value: preferences.locationPrivacyEnabled,
            onChanged: (value) => ref
                .read(appPreferencesProvider.notifier)
                .setLocationPrivacyEnabled(value),
            title: const Text('Privacidade de localização'),
            subtitle: Text(
              preferences.locationPrivacyEnabled
                  ? 'O app salva apenas pontos aproximados.'
                  : 'Localização opcional desativada por padrão.',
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
            title: const Text('Notificações do aparelho'),
            subtitle: Text(
              preferences.notificationsEnabled
                  ? 'Alertas ligados para curtidas, comentários, seguidores e mensagens.'
                  : 'Alertas desligados neste aparelho.',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('Limpar cache de imagens'),
            onTap: () => PaintingBinding.instance.imageCache.clear(),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Termos de uso'),
            onTap: () => context.push('/terms'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Política de privacidade'),
            onTap: () => context.push('/privacy'),
          ),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Sair da conta'),
            onTap: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
          const ListTile(
            leading: Icon(Icons.delete_forever_outlined),
            title: Text('Excluir conta'),
            subtitle: Text(
              'Requer Edge Function ou backend seguro. Veja o README.',
            ),
          ),
        ],
      ),
    );
  }
}
