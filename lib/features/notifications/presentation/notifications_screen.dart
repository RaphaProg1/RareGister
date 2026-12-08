import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/feed_home_button.dart';
import '../../auth/data/auth_providers.dart';
import '../data/notification_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificações'),
        actions: [
          TextButton(
            onPressed: user == null
                ? null
                : () async {
                    await ref
                        .read(notificationRepositoryProvider)
                        .markAllRead(user.id);
                    ref.invalidate(notificationsProvider);
                    ref.invalidate(unreadNotificationsCountProvider);
                  },
            child: const Text('Ler todas'),
          ),
          const FeedHomeButton(),
        ],
      ),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(
          child: Text('Não foi possível carregar notificações.'),
        ),
        data: (notifications) => notifications.isEmpty
            ? const Center(child: Text('Você ainda não tem notificações.'))
            : ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return ListTile(
                    leading: Icon(
                      item.isRead
                          ? Icons.notifications_none_rounded
                          : Icons.notifications_active_rounded,
                    ),
                    title: Text(item.title),
                    subtitle: Text(item.body),
                    onTap: () async {
                      await ref
                          .read(notificationRepositoryProvider)
                          .markRead(item.id);
                      ref.invalidate(notificationsProvider);
                      ref.invalidate(unreadNotificationsCountProvider);
                      if (item.relatedPostId != null && context.mounted) {
                        context.push('/posts/${item.relatedPostId}');
                      } else if (item.relatedUserId != null &&
                          context.mounted) {
                        context.push('/u/${item.relatedUserId}');
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}
