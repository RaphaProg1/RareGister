import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/post_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../posts/data/post_providers.dart';

class SavedPostsScreen extends ConsumerWidget {
  const SavedPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedPostsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.saved),
        actions: const [FeedHomeButton()],
      ),
      body: saved.when(
        loading: () => const SkeletonList(),
        error: (_, __) => ErrorState(
          message: 'Não foi possível carregar seus salvos.',
          onRetry: () => ref.invalidate(savedPostsProvider),
        ),
        data: (posts) => posts.isEmpty
            ? const EmptyState(
                title: 'Sem salvos',
                message:
                    'Toque no marcador de uma publicação para guardar aqui.',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: posts.length,
                itemBuilder: (_, index) => PostCard(post: posts[index]),
              ),
      ),
    );
  }
}
