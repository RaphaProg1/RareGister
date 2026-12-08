import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../domain/boost_request.dart';
import 'boost_repository.dart';

final boostRepositoryProvider = Provider<BoostRepository>(
  (ref) => BoostRepository(),
);

final myBoostRequestsProvider = FutureProvider<List<BoostRequest>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(boostRepositoryProvider).mine(user.id);
});

final activeBoostsProvider = FutureProvider<List<BoostRequest>>((ref) {
  return ref.watch(boostRepositoryProvider).activeForFeed();
});
