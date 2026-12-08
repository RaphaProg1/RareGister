import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../domain/direct_message.dart';
import 'message_repository.dart';

final messageRepositoryProvider = Provider<MessageRepository>(
  (ref) => MessageRepository(),
);

final inboxProvider = FutureProvider<List<MessagePreview>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Future.value([]);
  return ref.watch(messageRepositoryProvider).inbox(user.id);
});

final messageThreadProvider =
    FutureProvider.family<List<DirectMessage>, String>((ref, otherId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Future.value([]);
  return ref.watch(messageRepositoryProvider).thread(user.id, otherId);
});
