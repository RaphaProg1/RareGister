import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/data/auth_providers.dart';
import '../../profile/data/profile_providers.dart';
import '../data/admin_providers.dart';
import '../data/admin_repository.dart';

class AdminPanelScreen extends ConsumerStatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  ConsumerState<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends ConsumerState<AdminPanelScreen> {
  final _userSearch = TextEditingController();
  String? _busyAction;
  List<AdminUser> _users = const [];
  bool _searchingUsers = false;

  @override
  void dispose() {
    _userSearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(myProfileProvider).valueOrNull;
    final isAdmin = profile?.isAdmin == true ||
        AppConstants.isLocalAdmin(userId: user?.id, email: user?.email);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin'),
        actions: const [FeedHomeButton()],
      ),
      body: !isAdmin
          ? const EmptyState(
              title: 'Acesso restrito',
              message: 'Somente administradores podem abrir este painel.',
            )
          : RefreshIndicator(
              onRefresh: () async => ref.invalidate(adminDashboardProvider),
              child: ref.watch(adminDashboardProvider).when(
                    loading: () => const SkeletonList(),
                    error: (error, _) => ErrorState(
                      message:
                          'Não foi possível carregar o painel.\n\nSe você ainda não rodou os SQLs de admin, rode o 012 e depois o 016 no Supabase.\n\n$error',
                      onRetry: () => ref.invalidate(adminDashboardProvider),
                    ),
                    data: _buildDashboard,
                  ),
            ),
    );
  }

  Widget _buildDashboard(AdminDashboard dashboard) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          'Moderação RareGister',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          'Denúncias, anúncios, eventos e selos especiais.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        _StatsGrid(stats: dashboard.stats),
        const SizedBox(height: 22),
        _SectionHeader(
          title: 'Usuários e selos',
          actionLabel: 'Buscar',
          onAction: _runUserSearch,
        ),
        _UserSearchPanel(
          controller: _userSearch,
          users: _users,
          searching: _searchingUsers,
          busyAction: _busyAction,
          onSearch: _runUserSearch,
          onToggleCollaborator: _toggleCollaborator,
        ),
        const SizedBox(height: 22),
        _SectionHeader(
          title: 'Denúncias abertas',
          actionLabel: 'Atualizar',
          onAction: () => ref.invalidate(adminDashboardProvider),
        ),
        if (dashboard.reports.isEmpty)
          const _InlineEmpty(
            icon: Icons.verified_user_outlined,
            title: 'Nenhuma denúncia aberta',
            message: 'Quando alguém denunciar um post, ele aparece aqui.',
          )
        else
          ...dashboard.reports.map(_reportCard),
        const SizedBox(height: 22),
        _SectionHeader(
          title: context.l10n.ads,
          actionLabel: 'Abrir área',
          onAction: () => context.push('/boosts'),
        ),
        if (dashboard.boosts.isEmpty)
          const _InlineEmpty(
            icon: Icons.campaign_outlined,
            title: 'Nenhum anúncio ativo',
            message: 'Anúncios gratuitos e pendentes aparecem aqui.',
          )
        else
          ...dashboard.boosts.map(_boostCard),
        const SizedBox(height: 22),
        _SectionHeader(
          title: 'Eventos próximos',
          actionLabel: 'Criar evento',
          onAction: () => context.push('/events/new'),
        ),
        if (dashboard.events.isEmpty)
          const _InlineEmpty(
            icon: Icons.event_busy_outlined,
            title: 'Nenhum evento próximo',
            message: 'Eventos ativos cadastrados aparecem aqui.',
          )
        else
          ...dashboard.events.map(_eventCard),
      ],
    );
  }

  Widget _reportCard(AdminReport report) {
    final date = DateFormat.Md(Localizations.localeOf(context).toString())
        .add_jm()
        .format(report.createdAt.toLocal());
    return _AdminCard(
      icon: Icons.report_gmailerrorred_outlined,
      title: report.postTitle,
      subtitle: 'Denunciado por @${report.reporterName} em $date',
      body: report.reason,
      chips: [
        _StatusChip(label: report.status == 'open' ? 'Aberta' : report.status),
        _StatusChip(
          label: report.postStatus == 'active' ? 'Post ativo' : 'Post oculto',
        ),
      ],
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.push('/posts/${report.postId}'),
          icon: const Icon(Icons.open_in_new_rounded),
          label: const Text('Ver post'),
        ),
        _ActionButton(
          busy: _busyAction == 'dismiss:${report.id}',
          icon: Icons.done_rounded,
          label: 'Dispensar',
          onPressed: () => _runAction(
            'dismiss:${report.id}',
            () => ref.read(adminRepositoryProvider).dismissReport(report.id),
            'Denúncia dispensada.',
          ),
        ),
        FilledButton.icon(
          onPressed: _busyAction == null
              ? () => _runAction(
                    'hide:${report.id}',
                    () => ref
                        .read(adminRepositoryProvider)
                        .reviewReport(report.id, hidePost: true),
                    'Post ocultado e denúncia revisada.',
                  )
              : null,
          icon: _busyAction == 'hide:${report.id}'
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.visibility_off_outlined),
          label: const Text('Ocultar post'),
        ),
      ],
    );
  }

  Widget _boostCard(AdminBoost boost) {
    final expires = DateFormat.yMd(Localizations.localeOf(context).toString())
        .format(boost.expiresAt.toLocal());
    return _AdminCard(
      icon: Icons.campaign_outlined,
      title: boost.title,
      subtitle: '${boost.businessName} • ${boost.category}',
      body: boost.targetUrl,
      chips: [
        _StatusChip(label: boost.status),
        _StatusChip(
          label: boost.planAmount == 0 ? 'Grátis' : 'R\$ ${boost.planAmount}',
        ),
        _StatusChip(label: 'Até $expires'),
      ],
      actions: [
        _ActionButton(
          busy: _busyAction == 'reject:${boost.id}',
          icon: Icons.block_outlined,
          label: 'Recusar',
          onPressed: () => _runAction(
            'reject:${boost.id}',
            () => ref.read(adminRepositoryProvider).rejectBoost(boost.id),
            'Anúncio recusado.',
          ),
        ),
        _ActionButton(
          busy: _busyAction == 'expire:${boost.id}',
          icon: Icons.timer_off_outlined,
          label: 'Expirar',
          onPressed: () => _runAction(
            'expire:${boost.id}',
            () => ref.read(adminRepositoryProvider).expireBoost(boost.id),
            'Anúncio expirado.',
          ),
        ),
      ],
    );
  }

  Widget _eventCard(AdminEvent event) {
    final starts = DateFormat.yMd(Localizations.localeOf(context).toString())
        .add_jm()
        .format(event.startsAt.toLocal());
    return _AdminCard(
      icon: Icons.event_available_outlined,
      title: event.title,
      subtitle: '${event.city}, ${event.state} • $starts',
      body: 'Evento criado por ${event.userId.substring(0, 8)}.',
      chips: [_StatusChip(label: event.status)],
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.push('/events'),
          icon: const Icon(Icons.open_in_new_rounded),
          label: const Text('Ver eventos'),
        ),
        _ActionButton(
          busy: _busyAction == 'cancel:${event.id}',
          icon: Icons.event_busy_outlined,
          label: context.l10n.cancel,
          onPressed: () => _runAction(
            'cancel:${event.id}',
            () => ref.read(adminRepositoryProvider).cancelEvent(event.id),
            'Evento cancelado.',
          ),
        ),
      ],
    );
  }

  Future<void> _runUserSearch() async {
    if (_searchingUsers) return;
    final query = _userSearch.text.trim();
    if (query.length < 2) {
      setState(() => _users = const []);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite pelo menos 2 caracteres.')),
      );
      return;
    }
    setState(() => _searchingUsers = true);
    try {
      final users = await ref.read(adminRepositoryProvider).searchUsers(query);
      if (mounted) setState(() => _users = users);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$error')),
      );
    } finally {
      if (mounted) setState(() => _searchingUsers = false);
    }
  }

  Future<void> _toggleCollaborator(AdminUser user, bool enabled) async {
    await _runAction(
      'collaborator:${user.id}',
      () => ref.read(adminRepositoryProvider).setCollaborator(
            userId: user.id,
            enabled: enabled,
          ),
      enabled ? 'Colaborador adicionado.' : 'Colaborador removido.',
      invalidateDashboard: false,
    );
    await _runUserSearch();
  }

  Future<void> _runAction(
    String key,
    Future<void> Function() action,
    String successMessage, {
    bool invalidateDashboard = true,
  }) async {
    if (_busyAction != null) return;
    setState(() => _busyAction = key);
    try {
      await action();
      if (!mounted) return;
      if (invalidateDashboard) ref.invalidate(adminDashboardProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$error')),
      );
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }
}

class _UserSearchPanel extends StatelessWidget {
  const _UserSearchPanel({
    required this.controller,
    required this.users,
    required this.searching,
    required this.busyAction,
    required this.onSearch,
    required this.onToggleCollaborator,
  });

  final TextEditingController controller;
  final List<AdminUser> users;
  final bool searching;
  final String? busyAction;
  final VoidCallback onSearch;
  final Future<void> Function(AdminUser user, bool enabled)
      onToggleCollaborator;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => onSearch(),
                    decoration: const InputDecoration(
                      labelText: 'Buscar usuário',
                      hintText: 'Nome ou nome de usuário',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Buscar usuário',
                  onPressed: searching ? null : onSearch,
                  icon: searching
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (users.isEmpty)
              const _InlineEmpty(
                icon: Icons.manage_accounts_outlined,
                title: 'Busque um usuário',
                message:
                    'O selo Fundador é fixo para você. O selo Colaborador é controlado por aqui.',
              )
            else
              ...users.map(
                (user) => _AdminUserTile(
                  user: user,
                  busy: busyAction == 'collaborator:${user.id}',
                  onToggleCollaborator: onToggleCollaborator,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AdminUserTile extends StatelessWidget {
  const _AdminUserTile({
    required this.user,
    required this.busy,
    required this.onToggleCollaborator,
  });

  final AdminUser user;
  final bool busy;
  final Future<void> Function(AdminUser user, bool enabled)
      onToggleCollaborator;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        child: Text(
          user.displayName.trim().isEmpty
              ? '@'
              : user.displayName.trim()[0].toUpperCase(),
        ),
      ),
      title: Text(user.displayName),
      subtitle: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('@${user.username}'),
          if (user.isFounder) const _StatusChip(label: 'Fundador'),
          if (user.isCollaborator) const _StatusChip(label: 'Colaborador'),
          if (user.isAdmin) const _StatusChip(label: 'Admin'),
        ],
      ),
      trailing: busy
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Switch(
              value: user.isCollaborator,
              onChanged: user.isFounder
                  ? null
                  : (value) => onToggleCollaborator(user, value),
            ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.75,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      children: [
        _StatTile(label: 'Usuários', value: stats.users),
        _StatTile(label: 'Posts ativos', value: stats.posts),
        _StatTile(label: 'Denúncias', value: stats.openReports),
        _StatTile(label: context.l10n.ads, value: stats.activeBoosts),
        _StatTile(label: context.l10n.events, value: stats.upcomingEvents),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const Spacer(),
            Text('$value', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  const _AdminCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.chips,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String body;
  final List<Widget> chips;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (body.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(body),
            ],
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.busy,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final bool busy;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: busy ? null : onPressed,
      icon: busy
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon),
      label: Text(label),
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(message),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
