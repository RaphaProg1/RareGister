import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import 'auth_repository.dart';
import '../../../l10n/languages.dart';
import 'package:flutter/widgets.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(() => localeFor(ref.read(languagePreference)) ??
      resolveLanguage(WidgetsBinding.instance.platformDispatcher.locales, languages.keys)),
);

class AuthSessionSnapshot {
  const AuthSessionSnapshot({
    required this.isConfigured,
    required this.session,
  });

  final bool isConfigured;
  final Session? session;

  bool get isSignedIn => session?.user != null;
  User? get user => session?.user;
}

final authSessionProvider = StreamProvider<AuthSessionSnapshot>((ref) async* {
  final repo = ref.watch(authRepositoryProvider);
  if (!SupabaseService.isConfigured) {
    yield const AuthSessionSnapshot(isConfigured: false, session: null);
    return;
  }

  yield AuthSessionSnapshot(
    isConfigured: true,
    session: repo.currentSession,
  );

  await for (final state in repo.authStateChanges) {
    final session = state.event == AuthChangeEvent.signedOut
        ? null
        : state.session ?? repo.currentSession;
    yield AuthSessionSnapshot(isConfigured: true, session: session);
  }
});

final currentUserProvider = Provider<User?>((ref) {
  final authSession = ref.watch(authSessionProvider);
  return authSession.valueOrNull?.user;
});

class AuthActionController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> run(Future<void> Function(AuthRepository repo) action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => action(ref.read(authRepositoryProvider)),
    );
  }
}

final authActionProvider = AsyncNotifierProvider<AuthActionController, void>(
  AuthActionController.new,
);
