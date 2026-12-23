import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/validators.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../../auth/data/auth_providers.dart';
import '../data/event_providers.dart';
import '../data/event_repository.dart';

class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key});

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _addressHint = TextEditingController();
  final _recurrenceNote = TextEditingController();
  final _signupUrl = TextEditingController();
  final _whatsappUrl = TextEditingController();
  DateTime _startsAt = DateTime.now().add(const Duration(days: 1));
  DateTime? _endsAt;
  String _scheduleType = 'once';
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _city.dispose();
    _state.dispose();
    _addressHint.dispose();
    _recurrenceNote.dispose();
    _signupUrl.dispose();
    _whatsappUrl.dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startsAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startsAt),
    );
    if (time == null) return;
    setState(() {
      _startsAt =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _pickEnd() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _endsAt ?? _startsAt,
      firstDate: _startsAt,
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date == null) return;
    setState(() => _endsAt = DateTime(date.year, date.month, date.day, 23, 59));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(eventRepositoryProvider).create(
            user.id,
            CreateEventInput(
              title: _title.text,
              description: _description.text,
              city: _city.text,
              state: _state.text,
              addressHint: _addressHint.text,
              scheduleType: _scheduleType,
              startsAt: _startsAt,
              endsAt: _scheduleType == 'range' ? _endsAt : null,
              recurrenceNote: _recurrenceNote.text,
              signupUrl: _signupUrl.text,
              whatsappUrl: _whatsappUrl.text,
            ),
          );
      ref.invalidate(upcomingEventsProvider);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha ao criar evento: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter =
        DateFormat.yMd(Localizations.localeOf(context).toString()).add_jm();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar evento'),
        actions: const [FeedHomeButton()],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              validator: (value) => Validators.requiredText(
                value,
                'título',
                max: 90,
              ),
              decoration: const InputDecoration(labelText: 'Nome do evento'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              validator: (value) => Validators.optionalText(
                value,
                'descrição',
                max: 700,
              ),
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(labelText: context.l10n.description),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _city,
                    validator: (value) =>
                        Validators.requiredText(value, 'cidade', max: 60),
                    decoration: InputDecoration(labelText: context.l10n.city),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 96,
                  child: TextFormField(
                    controller: _state,
                    validator: (value) =>
                        Validators.requiredText(value, 'UF', max: 2),
                    decoration: const InputDecoration(labelText: 'UF'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressHint,
              validator: (value) => Validators.optionalText(
                value,
                'local',
                max: 160,
              ),
              decoration: const InputDecoration(
                labelText: 'Local aproximado',
                helperText:
                    'Exemplo: Avenida principal, estacionamento ou praça.',
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'once', label: Text('Uma vez')),
                ButtonSegment(value: 'weekly', label: Text('Semanal')),
                ButtonSegment(value: 'range', label: Text('Período')),
              ],
              selected: {_scheduleType},
              onSelectionChanged: _saving
                  ? null
                  : (value) => setState(() => _scheduleType = value.first),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('Início'),
              subtitle: Text(formatter.format(_startsAt)),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: _saving ? null : _pickStart,
            ),
            if (_scheduleType == 'range')
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_available_outlined),
                title: const Text('Fim do período'),
                subtitle: Text(
                  _endsAt == null
                      ? 'Escolha a data final'
                      : DateFormat.yMd(
                              Localizations.localeOf(context).toString())
                          .format(_endsAt!),
                ),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: _saving ? null : _pickEnd,
              ),
            TextFormField(
              controller: _recurrenceNote,
              validator: (value) => Validators.optionalText(
                value,
                'observação de agenda',
                max: 160,
              ),
              decoration: const InputDecoration(
                labelText: 'Observação da agenda',
                helperText: 'Exemplo: toda terça às 20h.',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _signupUrl,
              validator: (value) => Validators.optionalUrl(value),
              decoration: const InputDecoration(
                labelText: 'Link de inscrição opcional',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _whatsappUrl,
              validator: (value) => Validators.optionalUrl(value),
              decoration: const InputDecoration(
                labelText: 'Grupo do WhatsApp opcional',
              ),
            ),
            const SizedBox(height: 20),
            PrimaryActionButton(
              label: 'Publicar evento',
              icon: Icons.publish_outlined,
              loading: _saving,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
