import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../domain/app_notification.dart';

class NotificationRepository {
  SupabaseClient get _client => SupabaseService.client;

  Future<List<AppNotification>> listMine(String userId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50),
      message: 'As notificações demoraram demais. Tente novamente.',
    );
    return data.map(AppNotification.fromMap).toList();
  }

  Future<void> markRead(String id) async {
    await NetworkTimeout.run(
      _client.from('notifications').update({'is_read': true}).eq('id', id),
    );
  }

  Future<void> markAllRead(String userId) async {
    await NetworkTimeout.run(
      _client
          .from('notifications')
          .update({'is_read': true}).eq('user_id', userId),
    );
  }

  Future<int> unreadCount(String userId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('notifications')
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false),
      message: 'Não foi possível contar notificações agora.',
    );
    return data.length;
  }
}
