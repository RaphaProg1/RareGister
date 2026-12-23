import 'package:raregister/l10n/languages.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/post_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../posts/data/post_providers.dart';
import '../../posts/domain/post.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/domain/profile.dart';

final exploreQueryProvider = StateProvider<String>((ref) => '');
final exploreCategoryProvider = StateProvider<String?>((ref) => null);
final exploreRarityProvider = StateProvider<String?>((ref) => null);

final exploreResultsProvider = FutureProvider<List<CarPost>>((ref) {
  final query = ref.watch(exploreQueryProvider);
  final category = ref.watch(exploreCategoryProvider);
  final rarity = ref.watch(exploreRarityProvider);
  return ref
      .watch(postRepositoryProvider)
      .explore(query: query, category: category, rarity: rarity);
});

final exploreUsersProvider = FutureProvider<List<Profile>>((ref) {
  final query = ref.watch(exploreQueryProvider);
  return ref.watch(profileRepositoryProvider).searchUsers(query);
});

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(exploreResultsProvider);
    final users = ref.watch(exploreUsersProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.explore),
        actions: const [FeedHomeButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Marca, modelo ou termo',
              ),
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 450), () {
                  ref.read(exploreQueryProvider.notifier).state = value;
                });
              },
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                DropdownButton<String?>(
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(12),
                  value: ref.watch(exploreCategoryProvider),
                  hint: Text(context.l10n.category),
                  items: <String?>[null, ...AppConstants.carCategories]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(
                            value == null ? 'Todas' : context.carLabel(value),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      ref.read(exploreCategoryProvider.notifier).state = value,
                ),
                const SizedBox(width: 12),
                DropdownButton<String?>(
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(12),
                  value: ref.watch(exploreRarityProvider),
                  hint: Text(context.l10n.rarity),
                  items: <String?>[null, ...AppConstants.rarities]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(
                            value == null ? 'Todas' : context.carLabel(value),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      ref.read(exploreRarityProvider.notifier).state = value,
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(exploreResultsProvider);
                ref.invalidate(exploreUsersProvider);
              },
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _UserResults(users: users)),
                  results.when(
                    loading: () => const SliverToBoxAdapter(
                      child: SkeletonList(),
                    ),
                    error: (error, _) => SliverToBoxAdapter(
                      child: ErrorState(
                        message:
                            'Busca indisponível agora.\n${friendlyError(error)}',
                        onRetry: () => ref.invalidate(exploreResultsProvider),
                      ),
                    ),
                    data: (posts) => posts.isEmpty
                        ? const SliverToBoxAdapter(
                            child: EmptyState(
                              title: 'Nenhum resultado',
                              message:
                                  'Tente marca, modelo, nome de usuário, categoria ou raridade.',
                            ),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.all(10),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: .72,
                                crossAxisSpacing: 6,
                                mainAxisSpacing: 8,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (_, index) => PostCard(
                                  post: posts[index],
                                  compact: true,
                                ),
                                childCount: posts.length,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserResults extends StatelessWidget {
  const _UserResults({required this.users});

  final AsyncValue<List<Profile>> users;

  @override
  Widget build(BuildContext context) {
    return users.when(
      loading: () => const SizedBox(height: 88),
      error: (_, __) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                'Usuários',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            SizedBox(
              height: 96,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final profile = items[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => context.push('/u/${profile.id}'),
                    child: SizedBox(
                      width: 76,
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage:
                                profile.avatarUrl?.isNotEmpty == true
                                    ? CachedNetworkImageProvider(
                                        profile.avatarUrl!,
                                      )
                                    : null,
                            child: profile.avatarUrl?.isNotEmpty == true
                                ? null
                                : const Icon(Icons.person_rounded),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '@${profile.username}',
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
      },
    );
  }
}
