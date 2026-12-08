import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../domain/profile.dart';
import 'profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(),
);

final myProfileProvider = FutureProvider<Profile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(profileRepositoryProvider).getById(user.id);
});

final profileByIdProvider = FutureProvider.family<Profile, String>((ref, id) {
  return ref.watch(profileRepositoryProvider).getById(id);
});

final isFollowingProvider = FutureProvider.family<bool, String>((
  ref,
  userId,
) async {
  final viewer = ref.watch(currentUserProvider);
  if (viewer == null || viewer.id == userId) return false;
  return ref.watch(profileRepositoryProvider).isFollowing(viewer.id, userId);
});

final followersProvider = FutureProvider.family<List<Profile>, String>((
  ref,
  userId,
) {
  return ref.watch(profileRepositoryProvider).followers(userId);
});

final followingProvider = FutureProvider.family<List<Profile>, String>((
  ref,
  userId,
) {
  return ref.watch(profileRepositoryProvider).following(userId);
});

final achievementsProvider =
    FutureProvider.family<List<AchievementAward>, String>((ref, userId) {
  return ref.watch(profileRepositoryProvider).achievements(userId);
});
