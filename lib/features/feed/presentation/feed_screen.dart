import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/boost_ad_card.dart';
import '../../../core/widgets/post_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../ads/data/boost_providers.dart';
import '../../ads/domain/boost_request.dart';
import '../../notifications/data/notification_providers.dart';
import '../../posts/data/post_providers.dart';
import '../../stories/data/story_providers.dart';
import '../../stories/domain/story.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    final activeBoosts =
        ref.watch(activeBoostsProvider).valueOrNull ?? const [];
    final unreadNotifications = ref.watch(unreadNotificationsCountProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'RareGister',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/messages'),
            icon: const Icon(Icons.send_outlined),
            tooltip: 'Mensagens',
          ),
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: (unreadNotifications.valueOrNull ?? 0) == 0
                ? const Icon(Icons.notifications_none_rounded)
                : Badge(
                    label: Text('${unreadNotifications.valueOrNull}'),
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
            tooltip: 'Notificações',
          ),
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configurações',
          ),
        ],
      ),
      body: feed.when(
        loading: () => const SkeletonList(),
        error: (error, _) => ErrorState(
          message: 'Não foi possível carregar o feed.\n${friendlyError(error)}',
          onRetry: () => ref.read(feedProvider.notifier).refresh(),
        ),
        data: (posts) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(activeBoostsProvider);
            await ref.read(feedProvider.notifier).refresh();
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.pixels >
                  notification.metrics.maxScrollExtent - 480) {
                ref.read(feedProvider.notifier).loadMore();
              }
              return false;
            },
            child: posts.isEmpty
                ? ListView(
                    children: [
                      const _Stories(),
                      const _Highlights(),
                      if (activeBoosts.isNotEmpty)
                        BoostAdCard(ad: activeBoosts.first),
                      const EmptyState(
                        title: 'Nada por aqui ainda',
                        message:
                            'Quando usuários publicarem carros, eles aparecerão aqui.',
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: posts.length +
                        2 +
                        _topAdSlots(activeBoosts) +
                        _adSlots(posts.length, activeBoosts),
                    itemBuilder: (context, index) {
                      if (index == 0) return const _Stories();
                      if (index == 1) return const _Highlights();
                      if (activeBoosts.isNotEmpty && index == 2) {
                        return BoostAdCard(ad: activeBoosts.first);
                      }
                      final feedIndex = index - 2 - _topAdSlots(activeBoosts);
                      if (_isAdIndex(feedIndex, activeBoosts)) {
                        final adIndex =
                            ((feedIndex ~/ 5) + 1) % activeBoosts.length;
                        return BoostAdCard(ad: activeBoosts[adIndex]);
                      }
                      final postIndex =
                          feedIndex - _adsBefore(feedIndex, activeBoosts);
                      return PostCard(post: posts[postIndex]);
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

int _topAdSlots(List<BoostRequest> boosts) {
  return boosts.isEmpty ? 0 : 1;
}

int _adSlots(int postCount, List<BoostRequest> boosts) {
  if (boosts.isEmpty || postCount < 4) return 0;
  return postCount ~/ 4;
}

bool _isAdIndex(int feedIndex, List<BoostRequest> boosts) {
  return boosts.isNotEmpty && feedIndex > 0 && feedIndex % 5 == 4;
}

int _adsBefore(int feedIndex, List<BoostRequest> boosts) {
  if (boosts.isEmpty) return 0;
  return (feedIndex + 1) ~/ 5;
}

class _Stories extends ConsumerWidget {
  const _Stories();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(activeStoriesProvider);
    return SizedBox(
      height: 112,
      child: stories.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          scrollDirection: Axis.horizontal,
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => const CircleAvatar(radius: 32),
        ),
        error: (_, __) => ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          scrollDirection: Axis.horizontal,
          children: const [_CreateStoryBubble()],
        ),
        data: (items) => ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          scrollDirection: Axis.horizontal,
          itemCount: items.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            if (index == 0) return const _CreateStoryBubble();
            return _StoryBubble(story: items[index - 1]);
          },
        ),
      ),
    );
  }
}

class _CreateStoryBubble extends StatelessWidget {
  const _CreateStoryBubble();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(38),
      onTap: () => context.push('/stories/new'),
      child: const SizedBox(
        width: 74,
        child: Column(
          children: [
            CircleAvatar(
              radius: 32,
              child: Icon(Icons.add_rounded),
            ),
            SizedBox(height: 6),
            Text(
              'Seu momento',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryBubble extends StatelessWidget {
  const _StoryBubble({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context) {
    final avatar = story.profile?.avatarUrl;
    return InkWell(
      borderRadius: BorderRadius.circular(38),
      onTap: () => context.push('/stories/${story.id}'),
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 30,
                backgroundImage: avatar?.isNotEmpty == true
                    ? CachedNetworkImageProvider(avatar!)
                    : story.isVideo
                        ? null
                        : CachedNetworkImageProvider(story.imageUrl),
                child: avatar?.isNotEmpty == true
                    ? null
                    : story.isVideo
                        ? const Icon(Icons.play_arrow_rounded)
                        : null,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              story.profile?.username ?? 'momento',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Highlights extends ConsumerWidget {
  const _Highlights();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child:
              Text('Destaques', style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 92,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: AppConstants.highlights.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final label = AppConstants.highlights[index];
              return InkWell(
                borderRadius: BorderRadius.circular(40),
                onTap: () {
                  if (label == 'Eventos') {
                    context.push('/events');
                    return;
                  }
                  if (label == 'Top do mês') {
                    context.push('/monthly-highlights');
                    return;
                  }
                  final queryLabel = switch (label) {
                    'Clássicos' => 'Clássico',
                    'Perto de você' => 'Perto de você',
                    _ => label,
                  };
                  ref.read(feedProvider.notifier).setHighlight(queryLabel);
                },
                child: SizedBox(
                  width: 74,
                  child: Column(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        child: const Icon(Icons.local_fire_department_rounded),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
