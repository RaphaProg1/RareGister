import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/post_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../posts/data/post_providers.dart';

class MonthlyHighlightsScreen extends ConsumerWidget {
  const MonthlyHighlightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Top do mês'),
          actions: const [FeedHomeButton()],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Atual'),
              Tab(text: 'Mês passado'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _MonthlyTab(previousMonth: false),
            _MonthlyTab(previousMonth: true),
          ],
        ),
      ),
    );
  }
}

class _MonthlyTab extends ConsumerWidget {
  const _MonthlyTab({required this.previousMonth});

  final bool previousMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(monthlyTopPostsProvider(previousMonth));
    return posts.when(
      loading: () => const SkeletonList(),
      error: (error, _) => ErrorState(
        message:
            'Não foi possível carregar os destaques.\n${friendlyError(error)}',
        onRetry: () => ref.invalidate(monthlyTopPostsProvider(previousMonth)),
      ),
      data: (items) => items.isEmpty
          ? const EmptyState(
              title: 'Sem destaques ainda',
              message: 'Os carros mais curtidos do período aparecem aqui.',
            )
          : RefreshIndicator(
              onRefresh: () async =>
                  ref.invalidate(monthlyTopPostsProvider(previousMonth)),
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) => Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            child: Text('${index + 1}'),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${items[index].likesCount} curtidas',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    PostCard(post: items[index]),
                  ],
                ),
              ),
            ),
    );
  }
}
