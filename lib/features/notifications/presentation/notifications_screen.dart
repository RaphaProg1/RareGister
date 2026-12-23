import 'package:raregister/l10n/languages.dart';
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
        title: Text(context.l10n.notifications),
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
            child: Text(context.l10n.readAll),
          ),
          const FeedHomeButton(),
        ],
      ),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Text(context.l10n.alertError),
        ),
        data: (notifications) => notifications.isEmpty
            ? Center(child: Text(context.l10n.noAlerts))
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
                    title: Text(switch (item.type) {
                      'like' => context.l10n.newLike,
                      'comment' => context.l10n.newComment,
                      'follow' => context.l10n.newFollower,
                      'message' => context.l10n.newMessage,
                      _ => item.title,
                    }),
                    subtitle: Text(localizedNotificationBody(
                        context, item.type, item.body)),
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

// Older notifications store a rendered sentence, not separate actor metadata.
// Only match the exact template for its event; never translate a direct message.
String localizedNotificationBody(
    BuildContext context, String type, String body) {
  final template = switch (type) {
    'like' => (' curtiu sua publicação.', context.l10n.likedPost),
    'follow' => (' começou a seguir você.', context.l10n.startedFollowing),
    'comment' => (' comentou na sua publicação.', context.l10n.commentedPost),
    _ => null,
  };
  if (template == null || !body.endsWith(template.$1)) return body;
  return template.$2(body.substring(0, body.length - template.$1.length));
}
