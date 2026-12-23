import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/state_views.dart';
import '../data/event_providers.dart';
import '../domain/car_event.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(upcomingEventsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.events),
        actions: const [FeedHomeButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/events/new'),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Criar'),
      ),
      body: events.when(
        loading: () => const SkeletonList(),
        error: (error, _) => ErrorState(
          message:
              'Não foi possível carregar eventos.\n${friendlyError(error)}',
          onRetry: () => ref.invalidate(upcomingEventsProvider),
        ),
        data: (items) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(upcomingEventsProvider),
          child: items.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 80),
                    EmptyState(
                      title: 'Nenhum evento anunciado',
                      message:
                          'Quando a comunidade cadastrar encontros, eles aparecem aqui.',
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _EventCard(
                    event: items[index],
                  ),
                ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final CarEvent event;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat.yMd(Localizations.localeOf(context).toString())
        .add_jm()
        .format(event.startsAt.toLocal());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(event.scheduleLabel),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('$date • ${event.city}/${event.state}'),
            if (event.addressHint?.isNotEmpty ?? false)
              Text(event.addressHint!),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(event.description),
            ],
            if (event.recurrenceNote?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(event.recurrenceNote!),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (event.signupUrl?.isNotEmpty ?? false)
                  OutlinedButton.icon(
                    onPressed: () => _open(event.signupUrl!),
                    icon: const Icon(Icons.how_to_reg_outlined),
                    label: const Text('Inscrição'),
                  ),
                if (event.whatsappUrl?.isNotEmpty ?? false)
                  OutlinedButton.icon(
                    onPressed: () => _open(event.whatsappUrl!),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Grupo'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(String link) async {
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
