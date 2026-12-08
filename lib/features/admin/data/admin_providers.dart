import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(),
);

final adminDashboardProvider = FutureProvider<AdminDashboard>((ref) {
  return ref.watch(adminRepositoryProvider).dashboard();
});
