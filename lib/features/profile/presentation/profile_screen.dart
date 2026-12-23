import 'package:raregister/l10n/languages.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/data/auth_providers.dart';
import '../../posts/data/post_providers.dart';
import '../../posts/domain/post.dart';
import '../data/profile_providers.dart';
import '../domain/profile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewer = ref.watch(currentUserProvider);
    final id = userId ?? viewer?.id;
    if (id == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final profile = ref.watch(profileByIdProvider(id));
    final posts = ref.watch(postsByUserProvider(id));
    final achievements = ref.watch(achievementsProvider(id));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.profile),
        actions: [
          if (userId == null)
            IconButton(
              onPressed: () => context.push('/settings'),
              icon: const Icon(Icons.settings_outlined),
              tooltip: context.l10n.settings,
            ),
          const FeedHomeButton(),
        ],
      ),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          message:
              'Não foi possível carregar o perfil.\n${friendlyError(error)}',
          onRetry: () => ref.invalidate(profileByIdProvider(id)),
        ),
        data: (profile) {
          final own = viewer?.id == profile.id;
          final followState = ref.watch(isFollowingProvider(profile.id));
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(profileByIdProvider(profile.id));
              ref.invalidate(postsByUserProvider(profile.id));
              ref.invalidate(achievementsProvider(profile.id));
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      backgroundImage: profile.avatarUrl?.isNotEmpty == true
                          ? CachedNetworkImageProvider(profile.avatarUrl!)
                          : null,
                      child: profile.avatarUrl?.isNotEmpty == true
                          ? null
                          : const Icon(Icons.person_rounded, size: 42),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              Text(
                                profile.displayName,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              if (profile.isVerified)
                                Tooltip(
                                  message:
                                      'Verificado por 100+ avistamentos ou publicações.',
                                  child: Icon(
                                    Icons.verified_rounded,
                                    size: 20,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                            ],
                          ),
                          Text('@${profile.username}'),
                          if (profile.hasSpecialBadge) ...[
                            const SizedBox(height: 8),
                            _SpecialBadges(profile: profile),
                          ],
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: (profile.xp % 1000) / 1000,
                          ),
                          const SizedBox(height: 4),
                          Text('Nível ${profile.level} • ${profile.xp} XP'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (profile.bio?.isNotEmpty ?? false) Text(profile.bio!),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Count(label: 'Posts', value: profile.postsCount),
                    InkWell(
                      onTap: () => context.push('/u/${profile.id}/followers'),
                      child: _Count(
                        label: context.l10n.followers,
                        value: profile.followersCount,
                      ),
                    ),
                    InkWell(
                      onTap: () => context.push('/u/${profile.id}/following'),
                      child: _Count(
                        label: context.l10n.following,
                        value: profile.followingCount,
                      ),
                    ),
                    _Count(label: 'Avist.', value: profile.spotsCount),
                  ],
                ),
                const SizedBox(height: 14),
                if (own)
                  FilledButton.icon(
                    onPressed: () => context.push('/edit-profile'),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(context.l10n.editProfile),
                  )
                else if (viewer != null)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: followState.isLoading
                              ? null
                              : () async {
                                  final repo =
                                      ref.read(profileRepositoryProvider);
                                  final isFollowing =
                                      followState.valueOrNull ?? false;
                                  if (isFollowing) {
                                    await repo.unfollow(viewer.id, profile.id);
                                  } else {
                                    await repo.follow(viewer.id, profile.id);
                                  }
                                  ref.invalidate(
                                    isFollowingProvider(profile.id),
                                  );
                                  ref.invalidate(
                                    profileByIdProvider(profile.id),
                                  );
                                },
                          icon: Icon(
                            (followState.valueOrNull ?? false)
                                ? Icons.person_remove_outlined
                                : Icons.person_add_alt_1_rounded,
                          ),
                          label: Text(
                            (followState.valueOrNull ?? false)
                                ? 'Deixar de seguir'
                                : 'Seguir',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.push(
                            '/messages/${profile.id}',
                          ),
                          icon: const Icon(Icons.send_outlined),
                          label: Text(context.l10n.message),
                        ),
                      ),
                    ],
                  )
                else
                  OutlinedButton.icon(
                    onPressed: () => context.go(
                      '/login?from=${Uri.encodeComponent('/u/${profile.id}')}',
                    ),
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Entrar para interagir'),
                  ),
                const SizedBox(height: 18),
                _ProfileTabs(
                  profile: profile,
                  posts: posts,
                  achievements: achievements,
                  onRetryPosts: () => ref.invalidate(postsByUserProvider(id)),
                  onRetryAchievements: () =>
                      ref.invalidate(achievementsProvider(id)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileTabs extends StatefulWidget {
  const _ProfileTabs({
    required this.profile,
    required this.posts,
    required this.achievements,
    required this.onRetryPosts,
    required this.onRetryAchievements,
  });

  final Profile profile;
  final AsyncValue<List<CarPost>> posts;
  final AsyncValue<List<AchievementAward>> achievements;
  final VoidCallback onRetryPosts;
  final VoidCallback onRetryAchievements;

  @override
  State<_ProfileTabs> createState() => _ProfileTabsState();
}

class _ProfileTabsState extends State<_ProfileTabs> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _TabButton(
                label: context.l10n.posts,
                selected: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              _TabButton(
                label: context.l10n.badges,
                selected: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _tab == 0
              ? _PostsTab(
                  key: const ValueKey('posts'),
                  posts: widget.posts,
                  onRetry: widget.onRetryPosts,
                )
              : _AchievementsTab(
                  key: const ValueKey('achievements'),
                  profile: widget.profile,
                  achievements: widget.achievements,
                  onRetry: widget.onRetryAchievements,
                ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: selected ? Theme.of(context).colorScheme.primary : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PostsTab extends StatelessWidget {
  const _PostsTab({super.key, required this.posts, required this.onRetry});

  final AsyncValue<List<CarPost>> posts;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return posts.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorState(
        message:
            'Não foi possível carregar suas publicações.\n${friendlyError(error)}',
        onRetry: onRetry,
      ),
      data: (items) => items.isEmpty
          ? const EmptyState(
              title: 'Sem publicações',
              message: 'As publicações desse perfil aparecerão aqui.',
            )
          : GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 3,
                mainAxisSpacing: 3,
              ),
              itemBuilder: (context, index) => _ProfilePostTile(
                post: items[index],
              ),
            ),
    );
  }
}

class _ProfilePostTile extends StatelessWidget {
  const _ProfilePostTile({required this.post});

  final CarPost post;

  @override
  Widget build(BuildContext context) {
    final firstMedia = post.images.isEmpty ? null : post.images.first;
    return Semantics(
      button: true,
      label: 'Abrir publicação ${post.title}',
      child: InkWell(
        onTap: () => context.push('/posts/${post.id}'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (firstMedia == null)
                ColoredBox(
                  color: AppTheme.panelHigh,
                  child: Icon(
                    Icons.directions_car_filled_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else if (firstMedia.isVideo)
                ColoredBox(
                  color: AppTheme.panelHigh,
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    size: 36,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                )
              else
                CachedNetworkImage(
                  imageUrl: firstMedia.url,
                  fit: BoxFit.cover,
                  fadeInDuration: const Duration(milliseconds: 120),
                  placeholder: (_, __) => const ColoredBox(
                    color: AppTheme.panelHigh,
                  ),
                  errorWidget: (_, __, ___) => ColoredBox(
                    color: AppTheme.panelHigh,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.34),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.28),
                      ],
                    ),
                  ),
                ),
              ),
              if (post.images.length > 1 || firstMedia?.isVideo == true)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(
                    firstMedia?.isVideo == true
                        ? Icons.play_arrow_rounded
                        : Icons.collections_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              Positioned(
                left: 6,
                right: 6,
                bottom: 6,
                child: Text(
                  post.model,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(color: Colors.black54, blurRadius: 6),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementsTab extends StatelessWidget {
  const _AchievementsTab({
    super.key,
    required this.profile,
    required this.achievements,
    required this.onRetry,
  });

  final Profile profile;
  final AsyncValue<List<AchievementAward>> achievements;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return achievements.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorState(
        message: 'Não foi possível carregar os selos.\n${friendlyError(error)}',
        onRetry: onRetry,
      ),
      data: (items) => items.isEmpty && !profile.hasSpecialBadge
          ? const EmptyState(
              icon: Icons.workspace_premium_outlined,
              title: 'Sem selos ainda',
              message:
                  'Conquistas semanais e mensais desse perfil aparecerão aqui.',
            )
          : Wrap(
              spacing: 14,
              runSpacing: 18,
              children: [
                if (profile.isFounder)
                  const _SpecialBadge(
                    icon: Icons.emoji_events_rounded,
                    label: 'Fundador',
                  ),
                if (profile.isCollaborator)
                  const _SpecialBadge(
                    icon: Icons.handshake_rounded,
                    label: 'Colaborador',
                  ),
                ...items.map((award) => _AchievementCard(award)),
              ],
            ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard(this.award);

  final AchievementAward award;

  @override
  Widget build(BuildContext context) {
    return _BadgeMedal(
      icon: _achievementIcon(award.category),
      title: award.label,
      subtitle: '${award.periodLabel} #${award.rank}',
      footnote: award.xpReward > 0 ? '+${award.xpReward} XP' : null,
    );
    /*
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          child: const Icon(Icons.workspace_premium_rounded),
        ),
        title: Text(award.label),
        subtitle: Text(
          '${award.periodLabel} • ${award.categoryLabel} • #${award.rank}',
        ),
        trailing: award.xpReward > 0
            ? Text(
                '+${award.xpReward} XP',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                ),
              )
            : null,
      ),
    );
    */
  }

  IconData _achievementIcon(String category) {
    return switch (category) {
      'top_spotter' => Icons.remove_red_eye_rounded,
      'top_liked' => Icons.favorite_rounded,
      'top_commenter' => Icons.mode_comment_rounded,
      'community_builder' => Icons.groups_rounded,
      _ => Icons.workspace_premium_rounded,
    };
  }
}

class _SpecialBadges extends StatelessWidget {
  const _SpecialBadges({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (profile.isFounder)
          const _SpecialBadge(
            icon: Icons.emoji_events_rounded,
            label: 'Fundador',
          ),
        if (profile.isCollaborator)
          const _SpecialBadge(
            icon: Icons.handshake_rounded,
            label: 'Colaborador',
          ),
      ],
    );
  }
}

class _SpecialBadge extends StatelessWidget {
  const _SpecialBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return _BadgeMedal(icon: icon, title: label, compact: true);
    /*
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Selo $label',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: scheme.onPrimaryContainer),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    */
  }
}

class _BadgeMedal extends StatelessWidget {
  const _BadgeMedal({
    required this.icon,
    required this.title,
    this.subtitle,
    this.footnote,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? footnote;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final medalSize = compact ? 58.0 : 72.0;
    final width = compact ? 74.0 : 104.0;

    return Semantics(
      label: 'Selo $title',
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: medalSize,
              height: medalSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.primary,
                    scheme.primaryContainer,
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.18),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.22),
                    blurRadius: compact ? 12 : 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: scheme.onPrimary,
                size: compact ? 26 : 32,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w900,
                height: 1.08,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (footnote != null) ...[
              const SizedBox(height: 3),
              Text(
                footnote!,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$value', style: Theme.of(context).textTheme.titleMedium),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
