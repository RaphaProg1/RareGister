import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/preferences/app_preferences.dart';
import '../../../core/services/local_notification_service.dart';
import '../../../core/services/push_notification_service.dart';
import '../../auth/data/auth_providers.dart';
import '../data/notification_providers.dart';
import '../domain/app_notification.dart';

class LocalNotificationBridge extends ConsumerStatefulWidget {
  const LocalNotificationBridge({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LocalNotificationBridge> createState() =>
      _LocalNotificationBridgeState();
}

class _LocalNotificationBridgeState
    extends ConsumerState<LocalNotificationBridge> with WidgetsBindingObserver {
  static const _shownIdsKey = 'shown_notification_ids';
  Timer? _timer;
  StreamSubscription<String>? _localPayloadSub;
  StreamSubscription<String>? _pushRouteSub;
  bool _checking = false;
  bool _isForeground = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final service = PushNotificationService.instance;
    final locale = Localizations.localeOf(context).toLanguageTag();
    if(service.locale != locale) {
      service.locale = locale;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if(mounted) _syncPushSubscription();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _localPayloadSub = LocalNotificationService.instance.payloads.listen(
      _openRoute,
    );
    _pushRouteSub = PushNotificationService.instance.openedRoutes.listen(
      _openRoute,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rememberCurrentUnread();
      _syncPushSubscription();
      PushNotificationService.instance.handleInitialMessage();
    });
    _timer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (!_isForeground) _checkNow();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isForeground = true;
      _rememberCurrentUnread();
      _syncPushSubscription();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _isForeground = false;
      _checkNow();
    }
  }

  Future<void> _rememberCurrentUnread() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    if (!ref.read(appPreferencesProvider).notificationsEnabled) return;

    try {
      final repo = ref.read(notificationRepositoryProvider);
      final notifications = await repo.listMine(user.id);
      final unread = notifications.where((item) => !item.isRead).toList();
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_shownIdsKey)?.toSet() ?? <String>{};
      stored.addAll(unread.map((item) => item.id));
      await prefs.setStringList(_shownIdsKey, stored.take(100).toList());
    } catch (_) {
      // This bridge must never block visible app flows.
    }
  }

  Future<void> _syncPushSubscription() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final enabled = ref.read(appPreferencesProvider).notificationsEnabled;
    await PushNotificationService.instance.registerDevice(
      client: Supabase.instance.client,
      userId: user.id,
      enabled: enabled,
    );
  }

  Future<void> _checkNow() async {
    if (_checking) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    if (!ref.read(appPreferencesProvider).notificationsEnabled) return;

    _checking = true;
    try {
      final repo = ref.read(notificationRepositoryProvider);
      final notifications = await repo.listMine(user.id);
      final unread = notifications.where((item) => !item.isRead).toList();
      await _showNew(unread);
    } catch (_) {
      // Notification polling should never interrupt the visible app.
    } finally {
      _checking = false;
    }
  }

  Future<void> _showNew(List<AppNotification> unread) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_shownIdsKey);

    if (stored == null) {
      await prefs.setStringList(
        _shownIdsKey,
        unread.map((item) => item.id).take(100).toList(),
      );
      return;
    }

    final shown = stored.toSet();
    final fresh = unread.where((item) => !shown.contains(item.id)).take(3);

    for (final item in fresh.toList().reversed) {
      await LocalNotificationService.instance.show(
        id: item.id.hashCode & 0x7fffffff,
        title: item.title,
        body: item.body,
        payload: _payloadFor(item),
      );
      shown.add(item.id);
    }

    await prefs.setStringList(_shownIdsKey, shown.take(100).toList());
  }

  String? _payloadFor(AppNotification item) {
    if (item.relatedPostId != null) return '/posts/${item.relatedPostId}';
    if (item.relatedUserId != null) return '/u/${item.relatedUserId}';
    return null;
  }

  void _openRoute(String route) {
    if (!mounted || !route.startsWith('/')) return;
    context.push(route);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _localPayloadSub?.cancel();
    _pushRouteSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentUserProvider, (_, user) {
      if (user != null) _syncPushSubscription();
    });
    ref.listen(appPreferencesProvider, (_, __) => _syncPushSubscription());

    return widget.child;
  }
}
