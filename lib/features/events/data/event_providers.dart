import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/car_event.dart';
import 'event_repository.dart';

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => EventRepository(),
);

final upcomingEventsProvider = FutureProvider<List<CarEvent>>((ref) {
  return ref.watch(eventRepositoryProvider).listUpcoming();
});
