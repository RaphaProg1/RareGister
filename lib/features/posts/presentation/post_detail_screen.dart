import 'package:raregister/l10n/languages.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/back_to_feed_scope.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/raregister_video_player.dart';
import '../../../core/widgets/zoomable_media_viewer.dart';
import '../../auth/data/auth_providers.dart';
import '../data/post_providers.dart';
import '../domain/post.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _comment = TextEditingController();
  Comment? _replyingTo;
  bool _updatingSale = false;

  void _openLogin() {
    context.go('/login?from=${Uri.encodeComponent('/posts/${widget.id}')}');
  }

  Future<void> _openWhatsApp(CarPost post) async {
    final digits = post.salePhone?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (digits.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Telefone de venda indisponível.')),
      );
      return;
    }
    final phone = digits.startsWith('55') ? digits : '55$digits';
    final message = Uri.encodeComponent(
      'Olá, vi seu ${post.title} no RareGister, poderíamos negociar?',
    );
    final uri = Uri.parse('https://wa.me/$phone?text=$message');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o WhatsApp.')),
      );
    }
  }

  Future<void> _toggleSold(CarPost post) async {
    setState(() => _updatingSale = true);
    try {
      await ref.read(postRepositoryProvider).markSold(post.id, !post.isSold);
      ref.invalidate(postByIdProvider(post.id));
      ref.invalidate(feedProvider);
      ref.invalidate(postsByUserProvider(post.userId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              post.isSold
                  ? 'O anúncio voltou a ficar disponível.'
                  : 'Marcado como vendido.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingSale = false);
    }
  }

  Future<void> _deleteComment(CarPost post, Comment comment) async {
    try {
      await ref.read(postRepositoryProvider).deleteComment(comment.id);
      ref.invalidate(commentsProvider(post.id));
      ref.invalidate(postByIdProvider(post.id));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(error))),
        );
      }
    }
  }

  Future<void> _toggleCommentLike(Comment comment) async {
    final error =
        await ref.read(postActionProvider.notifier).toggleCommentLike(comment);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyError(error))),
      );
    }
  }

  Future<void> _toggleCommentPinned(Comment comment) async {
    final error = await ref
        .read(postActionProvider.notifier)
        .toggleCommentPinned(comment);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyError(error))),
      );
    }
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postValue = ref.watch(postByIdProvider(widget.id));
    final comments = ref.watch(commentsProvider(widget.id));
    final user = ref.watch(currentUserProvider);

    return BackToFeedScope(
      currentPath: '/posts/${widget.id}',
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.post),
          actions: const [FeedHomeButton()],
        ),
        body: postValue.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search_off_rounded, size: 44),
                  const SizedBox(height: 12),
                  Text(
                    'Não foi possível abrir esta publicação agora.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    friendlyError(error),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () =>
                        ref.invalidate(postByIdProvider(widget.id)),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(context.l10n.retry),
                  ),
                  TextButton(
                    onPressed: () => context.go('/feed'),
                    child: const Text('Voltar ao feed'),
                  ),
                ],
              ),
            ),
          ),
          data: (post) {
            final ownPost = user?.id == post.userId;
            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (post.images.isNotEmpty)
                  AspectRatio(
                    aspectRatio: 1,
                    child: PageView.builder(
                      itemCount: post.images.length,
                      itemBuilder: (context, index) {
                        final image = post.images[index];
                        if (image.isVideo) {
                          return RareGisterVideoPlayer(url: image.url);
                        }
                        return InkWell(
                          onTap: () => ZoomableMediaViewer.open(
                            context,
                            items: post.images,
                            initialIndex: index,
                          ),
                          child: CachedNetworkImage(
                            imageUrl: image.url,
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              post.title,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                          if (user != null)
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  context.push('/posts/${post.id}/edit');
                                }
                                if (value == 'delete') {
                                  final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title:
                                              const Text('Apagar publicação?'),
                                          content: const Text(
                                            'Essa publicação será removida do feed.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(
                                                context,
                                              ).pop(false),
                                              child: Text(context.l10n.cancel),
                                            ),
                                            FilledButton(
                                              onPressed: () => Navigator.of(
                                                context,
                                              ).pop(true),
                                              child: Text(context.l10n.delete),
                                            ),
                                          ],
                                        ),
                                      ) ??
                                      false;
                                  if (!confirmed) return;
                                  try {
                                    await ref
                                        .read(postRepositoryProvider)
                                        .deletePost(post.id);
                                    ref.invalidate(feedProvider);
                                    ref.invalidate(
                                      postsByUserProvider(post.userId),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Publicação apagada.'),
                                        ),
                                      );
                                      context.go('/feed');
                                    }
                                  } catch (error) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(friendlyError(error)),
                                        ),
                                      );
                                    }
                                  }
                                }
                                if (value == 'report') {
                                  await ref.read(postRepositoryProvider).report(
                                        post.id,
                                        user.id,
                                        'Conteudo denunciado pelo app',
                                      );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Denúncia enviada para análise.',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              itemBuilder: (_) => [
                                if (ownPost)
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Editar publicação'),
                                  ),
                                if (ownPost)
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Apagar publicação'),
                                  ),
                                if (!ownPost)
                                  PopupMenuItem(
                                    value: 'report',
                                    child: Text(context.l10n.report),
                                  ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${context.carLabel(post.category)} - ${context.carLabel(post.rarity)} - Visto em ${DateFormat.yMd(Localizations.localeOf(context).toString()).format((post.sightedAt ?? post.createdAt).toLocal())}',
                      ),
                      if (post.profile != null)
                        TextButton.icon(
                          onPressed: () =>
                              context.push('/u/${post.profile!.id}'),
                          icon: const Icon(Icons.person_outline_rounded),
                          label: Text('@${post.profile!.username}'),
                        ),
                      if (post.description?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 10),
                        Text(post.description!),
                      ],
                      if (post.city?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 10),
                        Text(
                          '${post.city}${post.state?.isNotEmpty == true ? ', ${post.state}' : ''}',
                        ),
                      ],
                      if (post.isForSale) ...[
                        const SizedBox(height: 16),
                        _SalePanel(
                          post: post,
                          ownPost: ownPost,
                          updating: _updatingSale,
                          onWhatsApp: () => _openWhatsApp(post),
                          onToggleSold: () => _toggleSold(post),
                        ),
                      ],
                      Row(
                        children: [
                          IconButton(
                            onPressed: user == null
                                ? _openLogin
                                : () async {
                                    final error = await ref
                                        .read(postActionProvider.notifier)
                                        .toggleLike(post);
                                    if (error != null && context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content:
                                                Text(friendlyError(error))),
                                      );
                                    }
                                  },
                            icon: Icon(
                              post.isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                            ),
                          ),
                          Text('${post.likesCount}'),
                          IconButton(
                            onPressed: user == null
                                ? _openLogin
                                : () async {
                                    final error = await ref
                                        .read(postActionProvider.notifier)
                                        .toggleSave(post);
                                    if (error != null && context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content:
                                                Text(friendlyError(error))),
                                      );
                                    }
                                  },
                            icon: Icon(
                              post.isSaved
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                            ),
                          ),
                          Text('${post.savesCount}'),
                        ],
                      ),
                      const Divider(height: 28),
                      Text(
                        'Comentários',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      if (user == null)
                        OutlinedButton.icon(
                          onPressed: _openLogin,
                          icon: const Icon(Icons.login_rounded),
                          label: const Text('Entrar para comentar'),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  if (_replyingTo != null)
                                    Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Respondendo ${_replyingTo!.profile?.displayName ?? 'usuário'}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Cancelar resposta',
                                            onPressed: () => setState(
                                              () => _replyingTo = null,
                                            ),
                                            icon: const Icon(
                                              Icons.close_rounded,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  TextField(
                                    controller: _comment,
                                    maxLength: 280,
                                    decoration: InputDecoration(
                                      labelText: _replyingTo == null
                                          ? 'Comente com respeito'
                                          : 'Escreva uma resposta',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: _replyingTo == null ? 20 : 0,
                              ),
                              child: IconButton.filled(
                                tooltip: 'Enviar comentário',
                                onPressed: () async {
                                  final parent = _replyingTo;
                                  final error = await ref
                                      .read(postActionProvider.notifier)
                                      .addComment(
                                        post.id,
                                        _comment.text,
                                        parentCommentId: parent?.id,
                                      );
                                  if (error != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(friendlyError(error)),
                                      ),
                                    );
                                    return;
                                  }
                                  _comment.clear();
                                  setState(() => _replyingTo = null);
                                },
                                icon: const Icon(Icons.send_rounded),
                              ),
                            ),
                          ],
                        ),
                      comments.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (_, __) => const Text(
                            'Não foi possível carregar comentários.'),
                        data: (items) {
                          final replies = <String, List<Comment>>{};
                          for (final item in items) {
                            final parent = item.parentCommentId;
                            if (parent != null) {
                              replies.putIfAbsent(parent, () => []).add(item);
                            }
                          }
                          final roots = items
                              .where((item) => item.parentCommentId == null)
                              .toList();
                          if (roots.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Text('Nenhum comentário ainda.'),
                            );
                          }
                          return Column(
                            children: roots
                                .map(
                                  (item) => _CommentTile(
                                    comment: item,
                                    replies: replies[item.id] ?? const [],
                                    canDelete:
                                        ownPost || item.userId == user?.id,
                                    canPin: ownPost,
                                    canInteract: user != null,
                                    onReply: () =>
                                        setState(() => _replyingTo = item),
                                    onDelete: () => _deleteComment(post, item),
                                    onLike: () => _toggleCommentLike(item),
                                    onPin: () => _toggleCommentPinned(item),
                                    onReplyLike: _toggleCommentLike,
                                    onReplyDelete: (reply) =>
                                        _deleteComment(post, reply),
                                    canDeleteReply: (reply) =>
                                        ownPost || reply.userId == user?.id,
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.replies,
    required this.canDelete,
    required this.canPin,
    required this.canInteract,
    required this.onReply,
    required this.onDelete,
    required this.onLike,
    required this.onPin,
    required this.onReplyLike,
    required this.onReplyDelete,
    required this.canDeleteReply,
  });

  final Comment comment;
  final List<Comment> replies;
  final bool canDelete;
  final bool canPin;
  final bool canInteract;
  final VoidCallback onReply;
  final VoidCallback onDelete;
  final VoidCallback onLike;
  final VoidCallback onPin;
  final ValueChanged<Comment> onReplyLike;
  final ValueChanged<Comment> onReplyDelete;
  final bool Function(Comment reply) canDeleteReply;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CommentBody(
            comment: comment,
            canDelete: canDelete,
            canPin: canPin,
            canInteract: canInteract,
            onReply: onReply,
            onDelete: onDelete,
            onLike: onLike,
            onPin: onPin,
          ),
          if (replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 28, top: 6),
              child: Column(
                children: replies
                    .map(
                      (reply) => _CommentBody(
                        comment: reply,
                        dense: true,
                        canDelete: canDeleteReply(reply),
                        canPin: false,
                        canInteract: canInteract,
                        onReply: onReply,
                        onDelete: () => onReplyDelete(reply),
                        onLike: () => onReplyLike(reply),
                        onPin: () {},
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommentBody extends StatelessWidget {
  const _CommentBody({
    required this.comment,
    required this.canDelete,
    required this.canPin,
    required this.canInteract,
    required this.onReply,
    required this.onDelete,
    required this.onLike,
    required this.onPin,
    this.dense = false,
  });

  final Comment comment;
  final bool canDelete;
  final bool canPin;
  final bool canInteract;
  final VoidCallback onReply;
  final VoidCallback onDelete;
  final VoidCallback onLike;
  final VoidCallback onPin;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: comment.isPinned
            ? colorScheme.primaryContainer.withValues(alpha: 0.34)
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: comment.isPinned
              ? colorScheme.primary.withValues(alpha: 0.45)
              : colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(dense ? 10 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text(
                        comment.profile?.displayName ?? 'Usuário',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      if (comment.isPinned)
                        Icon(
                          Icons.push_pin_rounded,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                    ],
                  ),
                ),
                if (canDelete || canPin)
                  PopupMenuButton<String>(
                    tooltip: 'Opções do comentário',
                    onSelected: (value) {
                      if (value == 'delete') onDelete();
                      if (value == 'pin') onPin();
                    },
                    itemBuilder: (context) => [
                      if (canPin)
                        PopupMenuItem(
                          value: 'pin',
                          child: Text(
                            comment.isPinned
                                ? 'Desfixar comentário'
                                : 'Fixar comentário',
                          ),
                        ),
                      if (canDelete)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Apagar comentário'),
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(comment.body),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: canInteract ? onLike : null,
                  icon: Icon(
                    comment.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                  ),
                  label: Text('${comment.likesCount}'),
                ),
                if (!dense)
                  TextButton.icon(
                    onPressed: canInteract ? onReply : null,
                    icon: const Icon(Icons.reply_rounded, size: 18),
                    label: Text(context.l10n.reply),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SalePanel extends StatelessWidget {
  const _SalePanel({
    required this.post,
    required this.ownPost,
    required this.updating,
    required this.onWhatsApp,
    required this.onToggleSold,
  });

  final CarPost post;
  final bool ownPost;
  final bool updating;
  final VoidCallback onWhatsApp;
  final VoidCallback onToggleSold;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sold = post.isSold;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sold
            ? colorScheme.surfaceContainerHighest
            : colorScheme.primaryContainer.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: sold ? colorScheme.outlineVariant : colorScheme.primary,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                sold ? Icons.verified_outlined : Icons.sell_outlined,
                color:
                    sold ? colorScheme.onSurfaceVariant : colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  sold ? 'Vendido' : 'À venda',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sold
                ? 'O dono marcou este carro como vendido.'
                : 'Chame o vendedor pelo WhatsApp para negociar.',
          ),
          const SizedBox(height: 12),
          if (ownPost)
            FilledButton.icon(
              onPressed: updating ? null : onToggleSold,
              icon: updating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      sold
                          ? Icons.restart_alt_rounded
                          : Icons.check_circle_outline_rounded,
                    ),
              label: Text(sold ? 'Marcar disponível' : 'Marcar como vendido'),
            )
          else if (!sold)
            FilledButton.icon(
              onPressed: onWhatsApp,
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Negociar no WhatsApp'),
            ),
        ],
      ),
    );
  }
}
