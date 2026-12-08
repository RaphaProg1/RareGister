import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/feed_home_button.dart';
import '../data/profile_providers.dart';

enum FollowsMode { followers, following }

class FollowsScreen extends ConsumerWidget {
  const FollowsScreen({super.key, required this.userId, required this.mode});

  final String userId;
  final FollowsMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(
      mode == FollowsMode.followers
          ? followersProvider(userId)
          : followingProvider(userId),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(mode == FollowsMode.followers ? 'Seguidores' : 'Seguindo'),
        actions: const [FeedHomeButton()],
      ),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) =>
            const Center(child: Text('Não foi possível carregar a lista.')),
        data: (profiles) => profiles.isEmpty
            ? const Center(child: Text('Nada para mostrar ainda.'))
            : ListView.builder(
                itemCount: profiles.length,
                itemBuilder: (context, index) {
                  final profile = profiles[index];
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
                    subtitle: Text('@${profile.username}'),
                    onTap: () => context.push('/u/${profile.id}'),
                  );
                },
              ),
      ),
    );
  }
}
