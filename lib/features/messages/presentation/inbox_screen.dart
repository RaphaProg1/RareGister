import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/state_views.dart';
import '../data/message_providers.dart';
import '../domain/direct_message.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(inboxProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.messages),
        actions: const [FeedHomeButton()],
      ),
      body: inbox.when(
        loading: () => const SkeletonList(),
        error: (error, _) => ErrorState(
          message:
              'Não foi possível carregar suas mensagens.\n${friendlyError(error)}',
          onRetry: () => ref.invalidate(inboxProvider),
        ),
        data: (items) => items.isEmpty
            ? const EmptyState(
                title: 'Sem mensagens ainda',
                message: 'Abra um perfil e toque em Mensagem para iniciar.',
              )
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final profile = item.profile;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: profile.avatarUrl?.isNotEmpty == true
                          ? NetworkImage(profile.avatarUrl!)
                          : null,
                      child: profile.avatarUrl?.isNotEmpty == true
                          ? null
                          : const Icon(Icons.person_rounded),
                    ),
                    title: Text(profile.displayName),
                    subtitle: Text(
                      _previewText(item.lastMessage),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          DateFormat.Md(
                                  Localizations.localeOf(context).toString())
                              .add_jm()
                              .format(item.lastMessage.createdAt.toLocal()),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (item.unreadCount > 0)
                          Badge(label: Text('${item.unreadCount}')),
                      ],
                    ),
                    onTap: () => context.push('/messages/${profile.id}'),
                  );
                },
              ),
      ),
    );
  }
}

String _previewText(DirectMessage message) {
  final body = message.body.trim();
  if (body.isNotEmpty) return body;
  if (message.isAttachmentImage) return 'Imagem';
  if (message.isAttachmentVideo) return 'Vídeo';
  if (message.hasAttachment) return 'Arquivo';
  return 'Mensagem';
}
