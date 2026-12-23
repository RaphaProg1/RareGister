import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_providers.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/reset_password_screen.dart';
import '../../features/admin/presentation/admin_panel_screen.dart';
import '../../features/ads/presentation/boosts_screen.dart';
import '../../features/events/presentation/create_event_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/feed/presentation/monthly_highlights_screen.dart';
import '../../features/feed/presentation/feed_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/map/presentation/sightings_map_screen.dart';
import '../../features/messages/presentation/chat_screen.dart';
import '../../features/messages/presentation/inbox_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/posts/presentation/create_post_screen.dart';
import '../../features/posts/presentation/edit_post_screen.dart';
import '../../features/posts/presentation/post_detail_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/follows_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/saved_posts_screen.dart';
import '../../features/settings/presentation/legal_screen.dart';
import '../../features/settings/presentation/raregister_central_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/stories/presentation/create_story_screen.dart';
import '../../features/stories/presentation/story_viewer_screen.dart';
import '../services/supabase_service.dart';
import '../widgets/config_missing_screen.dart';
import '../widgets/error_screen.dart';
import '../widgets/home_shell.dart';
import '../widgets/not_found_screen.dart';
import '../widgets/splash_screen.dart';
import '../../l10n/languages.dart';
import '../../l10n/language_screen.dart';

final authRouterNotifierProvider = Provider<AuthRouterNotifier>((ref) {
  final notifier = AuthRouterNotifier(ref.read(authSessionProvider));
  ref.listen<AsyncValue<AuthSessionSnapshot>>(authSessionProvider, (_, next) {
    notifier.value = next;
  });
  ref.onDispose(notifier.dispose);
  return notifier;
});

final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authRouterNotifierProvider);
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final normalizedDeepLink = _normalizeRareGisterUri(state.uri);
      if (normalizedDeepLink != null && normalizedDeepLink != state.uri.path) {
        return normalizedDeepLink;
      }

      final path = state.uri.path;
      final isLegal = path == '/terms' || path == '/privacy';
      if (!SupabaseService.isConfigured && !isLegal) return '/config';
      if (path == '/splash' || path == '/config') return null;

      final isAuthPath = {
        '/onboarding',
        '/language',
        '/login',
        '/register',
        '/forgot-password',
        '/reset-password',
        '/login-callback',
      }.contains(path);
      final isPublicPostDetail = state.uri.pathSegments.length == 2 &&
          state.uri.pathSegments.first == 'posts';
      final authSession = authNotifier.value;
      final waitingForInitialSession =
          SupabaseService.isConfigured && authSession.isLoading;
      if (waitingForInitialSession && !isAuthPath && !isPublicPostDetail) {
        return '/splash?from=${Uri.encodeComponent(state.uri.toString())}';
      }

      final signedIn = authSession.valueOrNull?.isSignedIn ??
          (SupabaseService.isConfigured &&
              SupabaseService.client.auth.currentSession != null);
      if (!signedIn && !isAuthPath && !isPublicPostDetail) {
        return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
      }
      if (!signedIn &&
          {'/login', '/register', '/onboarding'}.contains(path) &&
          ref.read(languagePreference) == null) {
        return Uri(
            path: '/language',
            queryParameters: {'next': state.uri.toString()}).toString();
      }
      if (signedIn && isAuthPath && path != '/reset-password') return '/feed';
      return null;
    },
    routes: [
      GoRoute(
          path: '/language',
          builder: (_, state) =>
              LanguageScreen(next: state.uri.queryParameters['next'])),
      GoRoute(
          path: '/settings/language',
          builder: (_, __) => const LanguageScreen()),
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/config', builder: (_, __) => const ConfigMissingScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, state) =>
            LoginScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, __) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/login-callback',
        builder: (_, __) => const SplashScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            HomeShell(path: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/feed', builder: (_, __) => const FeedScreen()),
          GoRoute(path: '/explore', builder: (_, __) => const ExploreScreen()),
          GoRoute(
            path: '/create',
            builder: (_, __) => const CreatePostScreen(),
          ),
          GoRoute(path: '/map', builder: (_, __) => const SightingsMapScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
      GoRoute(
        path: '/posts/:id',
        builder: (_, state) =>
            PostDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/stories/new',
        builder: (_, __) => const CreateStoryScreen(),
      ),
      GoRoute(
        path: '/stories/:id',
        builder: (_, state) =>
            StoryViewerScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/messages', builder: (_, __) => const InboxScreen()),
      GoRoute(path: '/boosts', builder: (_, __) => const BoostsScreen()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminPanelScreen()),
      GoRoute(path: '/events', builder: (_, __) => const EventsScreen()),
      GoRoute(
        path: '/events/new',
        builder: (_, __) => const CreateEventScreen(),
      ),
      GoRoute(
        path: '/monthly-highlights',
        builder: (_, __) => const MonthlyHighlightsScreen(),
      ),
      GoRoute(
        path: '/messages/:userId',
        builder: (_, state) =>
            ChatScreen(userId: state.pathParameters['userId']!),
      ),
      GoRoute(
        path: '/posts/:id/edit',
        builder: (_, state) => EditPostScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/u/:id',
        builder: (_, state) =>
            ProfileScreen(userId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/u/:id/followers',
        builder: (_, state) => FollowsScreen(
          userId: state.pathParameters['id']!,
          mode: FollowsMode.followers,
        ),
      ),
      GoRoute(
        path: '/u/:id/following',
        builder: (_, state) => FollowsScreen(
          userId: state.pathParameters['id']!,
          mode: FollowsMode.following,
        ),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(path: '/saved', builder: (_, __) => const SavedPostsScreen()),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(
        path: '/central',
        builder: (_, __) => const RareGisterCentralScreen(),
      ),
      GoRoute(
        path: '/privacy',
        builder: (_, __) => const LegalScreen(type: LegalType.privacy),
      ),
      GoRoute(
        path: '/terms',
        builder: (_, __) => const LegalScreen(type: LegalType.terms),
      ),
      GoRoute(
        path: '/user-not-found',
        builder: (_, __) => const UserNotFoundScreen(),
      ),
    ],
    errorBuilder: (_, state) {
      final normalized = _normalizeRareGisterUri(state.uri);
      final postId = _postIdFromPath(normalized);
      if (postId != null) return PostDetailScreen(id: postId);
      return ErrorScreen(
        message: state.error?.message ?? 'Rota não encontrada.',
      );
    },
  );
});

String? _normalizeRareGisterUri(Uri uri) {
  if (uri.scheme == 'raregister') {
    if (uri.host == 'posts' && uri.pathSegments.isNotEmpty) {
      return '/posts/${uri.pathSegments.first}';
    }
    if (uri.host == 'reset-password') return '/reset-password';
    if (uri.host == 'login-callback') return '/login-callback';
    if (uri.pathSegments.length >= 2 && uri.pathSegments.first == 'posts') {
      return '/posts/${uri.pathSegments[1]}';
    }
    return null;
  }
  if ((uri.scheme == 'https' || uri.scheme == 'http') &&
      {
        'raregister.netlify.app',
        'raregister.app',
      }.contains(uri.host) &&
      uri.pathSegments.length >= 2 &&
      uri.pathSegments.first == 'posts') {
    return '/posts/${uri.pathSegments[1]}';
  }
  return null;
}

String? _postIdFromPath(String? path) {
  if (path == null) return null;
  final uri = Uri.tryParse(path);
  final segments = uri?.pathSegments ?? const <String>[];
  if (segments.length == 2 && segments.first == 'posts') {
    return segments[1];
  }
  return null;
}

class AuthRouterNotifier extends ChangeNotifier {
  AuthRouterNotifier(this._value);

  AsyncValue<AuthSessionSnapshot> _value;

  AsyncValue<AuthSessionSnapshot> get value => _value;

  set value(AsyncValue<AuthSessionSnapshot> next) {
    _value = next;
    notifyListeners();
  }
}
