import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/back_to_feed_scope.dart';
import '../../../core/widgets/raregister_video_player.dart';
import '../../auth/data/auth_providers.dart';
import '../data/story_providers.dart';

class StoryViewerScreen extends ConsumerWidget {
  const StoryViewerScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final story = ref.watch(storyByIdProvider(id));
    final user = ref.watch(currentUserProvider);
    return BackToFeedScope(
      currentPath: '/stories/$id',
      child: Scaffold(
        backgroundColor: Colors.black,
        body: story.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Não foi possível abrir o momento.\n${friendlyError(error)}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          data: (item) {
            final own = item.userId == user?.id;
            return Stack(
              children: [
                Positioned.fill(
                  child: item.isVideo
                      ? RareGisterVideoPlayer(
                          url: item.imageUrl,
                          autoPlay: true,
                          looping: true,
                        )
                      : CachedNetworkImage(
                          imageUrl: item.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              const Center(child: CircularProgressIndicator()),
                          errorWidget: (_, __, ___) => const Center(
                            child: Icon(Icons.broken_image_outlined),
                          ),
                        ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Voltar ao feed',
                            onPressed: () => context.go('/feed'),
                            icon: const Icon(Icons.close_rounded),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '@${item.profile?.username ?? 'usuario'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (own)
                            IconButton.filledTonal(
                              tooltip: 'Apagar momento',
                              onPressed: () async {
                                await ref
                                    .read(storyRepositoryProvider)
                                    .delete(item.id);
                                ref.invalidate(activeStoriesProvider);
                                if (context.mounted) context.go('/feed');
                              },
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (item.caption?.isNotEmpty == true)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 38,
                    child: SafeArea(
                      top: false,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: .58),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            item.caption!,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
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
