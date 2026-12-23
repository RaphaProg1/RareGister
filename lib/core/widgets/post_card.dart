import 'package:raregister/l10n/languages.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/posts/data/post_providers.dart';
import '../../features/posts/domain/post.dart';
import '../theme/app_theme.dart';
import '../utils/error_messages.dart';
import '../utils/share_links.dart';
import 'zoomable_media_viewer.dart';

class PostCard extends ConsumerStatefulWidget {
  const PostCard({super.key, required this.post, this.compact = false});

  final CarPost post;
  final bool compact;

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> {
  int _mediaIndex = 0;

  @override
  void didUpdateWidget(covariant PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.id != widget.post.id) {
      _mediaIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final compact = widget.compact;
    final date = DateFormat.yMd(Localizations.localeOf(context).toString())
        .format((post.sightedAt ?? post.createdAt).toLocal());
    final profile = post.profile;
    final avatarUrl = profile?.avatarUrl;
    final username = profile?.username ?? 'raregister';
    final location = [
      post.city,
      post.state,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(', ');

    if (compact) {
      final theme = Theme.of(context);
      return Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/posts/${post.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _PostMediaCarousel(
                  images: post.images,
                  index: _mediaIndex,
                  onChanged: (value) => setState(() => _mediaIndex = value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(context.carLabel(post.rarity), maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
                    const SizedBox(height: 4),
                    Text('@$username', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/posts/${post.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      backgroundImage: avatarUrl == null || avatarUrl.isEmpty
                          ? null
                          : CachedNetworkImageProvider(avatarUrl),
                      child: avatarUrl == null || avatarUrl.isEmpty
                          ? const Icon(Icons.person_rounded, size: 18)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '@$username',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontSize: 14),
                                ),
                              ),
                              if (profile?.isFounder == true) ...[
                                const SizedBox(width: 4),
                                _ProfileBadgeIcon(
                                  icon: Icons.emoji_events_rounded,
                                  label: 'Fundador',
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ] else if (profile?.isCollaborator == true) ...[
                                const SizedBox(width: 4),
                                _ProfileBadgeIcon(
                                  icon: Icons.handshake_rounded,
                                  label: 'Colaborador',
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ],
                            ],
                          ),
                          if (location.isNotEmpty)
                            Text(
                              location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    _RarityBadge(label: context.carLabel(post.rarity)),
                    if (post.isForSale) ...[
                      const SizedBox(width: 6),
                      _SaleBadge(sold: post.isSold),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: AspectRatio(
                aspectRatio: 1,
                child: _PostMediaCarousel(
                  images: post.images,
                  index: _mediaIndex,
                  onChanged: (value) => setState(() => _mediaIndex = value),
                ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 10, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!compact) ...[
                      Row(
                        children: [
                          IconButton(
                            tooltip: post.isLiked ? 'Descurtir' : 'Curtir',
                            onPressed: () async {
                              final error = await ref
                                  .read(postActionProvider.notifier)
                                  .toggleLike(post);
                              if (error != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(friendlyError(error))),
                                );
                              }
                            },
                            icon: Icon(
                              post.isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: post.isLiked ? Colors.redAccent : null,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Comentar',
                            onPressed: () => context.push('/posts/${post.id}'),
                            icon: const Icon(Icons.chat_bubble_outline_rounded),
                          ),
                          IconButton(
                            tooltip: context.l10n.share,
                            onPressed: () => Share.share(
                              ShareLinks.postText(
                                title: post.title,
                                postId: post.id,
                              ),
                            ),
                            icon: const Icon(Icons.ios_share_rounded),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: post.isSaved ? 'Remover salvo' : 'Salvar',
                            onPressed: () async {
                              final error = await ref
                                  .read(postActionProvider.notifier)
                                  .toggleSave(post);
                              if (error != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(friendlyError(error))),
                                );
                              }
                            },
                            icon: Icon(
                              post.isSaved
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          context.l10n.likeCount(post.likesCount),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: RichText(
                        text: TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium,
                          children: [
                            TextSpan(
                              text: '${post.title} ',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            TextSpan(
                              text: post.description?.trim().isNotEmpty == true
                                  ? post.description!.trim()
                                  : '${context.carLabel(post.category)} visto em $date',
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!compact && post.commentsCount > 0) ...[
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          context.l10n.viewComments(post.commentsCount),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '${context.carLabel(post.category)} - $date',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostMediaCarousel extends StatelessWidget {
  const _PostMediaCarousel({
    required this.images,
    required this.index,
    required this.onChanged,
  });

  final List<PostImage> images;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.directions_car_filled_outlined, size: 56),
      );
    }

    return Stack(
      children: [
        PageView.builder(
          itemCount: images.length,
          onPageChanged: onChanged,
          itemBuilder: (context, index) {
            final media = images[index];
            if (media.isVideo) {
              return Container(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.videocam_outlined, size: 56),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Icon(Icons.play_circle_fill_rounded),
                    ),
                  ],
                ),
              );
            }
            return InkWell(
              onTap: () => ZoomableMediaViewer.open(
                context,
                items: images,
                initialIndex: index,
              ),
              child: CachedNetworkImage(
                imageUrl: media.url,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (_, __, ___) =>
                    const Icon(Icons.broken_image_outlined),
              ),
            );
          },
        ),
        if (images.length > 1) ...[
          Positioned(
            top: 10,
            right: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: .58),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                child: Text(
                  '${index + 1}/${images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < images.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: i == index ? 16 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      color: i == index
                          ? AppTheme.neon
                          : Colors.white.withValues(alpha: .56),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SaleBadge extends StatelessWidget {
  const _SaleBadge({required this.sold});

  final bool sold;

  @override
  Widget build(BuildContext context) {
    final color = sold ? Theme.of(context).colorScheme.outline : Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: .45)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          sold ? 'Vendido' : 'À venda',
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _RarityBadge extends StatelessWidget {
  const _RarityBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.neon.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.neon.withValues(alpha: .45)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.neon,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ProfileBadgeIcon extends StatelessWidget {
  const _ProfileBadgeIcon({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        label: 'Selo $label',
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
