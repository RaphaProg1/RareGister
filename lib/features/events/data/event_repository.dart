import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../domain/car_event.dart';

class CreateEventInput {
  const CreateEventInput({
    required this.title,
    required this.description,
    required this.city,
    required this.state,
    this.addressHint,
    required this.scheduleType,
    required this.startsAt,
    this.endsAt,
    this.recurrenceNote,
    this.signupUrl,
    this.whatsappUrl,
  });

  final String title;
  final String description;
  final String city;
  final String state;
  final String? addressHint;
  final String scheduleType;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String? recurrenceNote;
  final String? signupUrl;
  final String? whatsappUrl;

  Map<String, dynamic> toMap(String userId) => {
        'user_id': userId,
        'title': title.trim(),
        'description': description.trim(),
        'city': city.trim(),
        'state': state.trim().toUpperCase(),
        'address_hint': _blankToNull(addressHint),
        'schedule_type': scheduleType,
        'starts_at': startsAt.toUtc().toIso8601String(),
        'ends_at': endsAt?.toUtc().toIso8601String(),
        'recurrence_note': _blankToNull(recurrenceNote),
        'signup_url': _blankToNull(signupUrl),
        'whatsapp_url': _blankToNull(whatsappUrl),
      };
}

String? _blankToNull(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? null : text;
}

class EventRepository {
  static const _select = '*, profile:profiles!car_events_user_id_fkey(*)';

  SupabaseClient get _client => SupabaseService.client;

  Future<List<CarEvent>> listUpcoming() async {
    final data = await NetworkTimeout.run(
      _client
          .from('car_events')
          .select(_select)
          .eq('status', 'active')
          .gte('starts_at', DateTime.now().toUtc().toIso8601String())
          .order('starts_at')
          .limit(60),
      message: 'Os eventos demoraram demais para responder.',
    );
    return data.map(CarEvent.fromMap).toList();
  }

  Future<void> create(String userId, CreateEventInput input) async {
    await NetworkTimeout.run(
      _client.from('car_events').insert(input.toMap(userId)),
      message: 'Não foi possível criar o evento agora.',
    );
  }

  Future<void> cancel(String eventId) async {
    await NetworkTimeout.run(
      _client.from('car_events').update({'status': 'cancelled'}).eq(
        'id',
        eventId,
      ),
      message: 'Não foi possível cancelar o evento agora.',
    );
  }
}
