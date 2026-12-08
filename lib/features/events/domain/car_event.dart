import 'package:equatable/equatable.dart';

import '../../profile/domain/profile.dart';

class CarEvent extends Equatable {
  const CarEvent({
    required this.id,
    required this.userId,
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
    required this.createdAt,
    this.profile,
  });

  final String id;
  final String userId;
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
  final DateTime createdAt;
  final Profile? profile;

  factory CarEvent.fromMap(Map<String, dynamic> map) {
    final rawProfile = map['profile'] ?? map['profiles'];
    return CarEvent(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      city: map['city'] as String,
      state: map['state'] as String,
      addressHint: map['address_hint'] as String?,
      scheduleType: map['schedule_type'] as String? ?? 'once',
      startsAt: DateTime.parse(map['starts_at'] as String),
      endsAt: DateTime.tryParse(map['ends_at'] as String? ?? ''),
      recurrenceNote: map['recurrence_note'] as String?,
      signupUrl: map['signup_url'] as String?,
      whatsappUrl: map['whatsapp_url'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      profile: rawProfile == null
          ? null
          : Profile.fromMap((rawProfile as Map).cast<String, dynamic>()),
    );
  }

  String get scheduleLabel => switch (scheduleType) {
        'weekly' => 'Semanal',
        'range' => 'Por período',
        _ => 'Uma vez',
      };

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        city,
        state,
        scheduleType,
        startsAt,
        endsAt,
      ];
}
