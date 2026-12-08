import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';

class AdminStats {
  const AdminStats({
    required this.users,
    required this.posts,
    required this.openReports,
    required this.activeBoosts,
    required this.upcomingEvents,
  });

  final int users;
  final int posts;
  final int openReports;
  final int activeBoosts;
  final int upcomingEvents;
}

class AdminDashboard {
  const AdminDashboard({
    required this.stats,
    required this.reports,
    required this.boosts,
    required this.events,
  });

  final AdminStats stats;
  final List<AdminReport> reports;
  final List<AdminBoost> boosts;
  final List<AdminEvent> events;
}

class AdminUser {
  const AdminUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.isFounder,
    required this.isCollaborator,
    required this.isAdmin,
    required this.isVerified,
  });

  final String id;
  final String username;
  final String displayName;
  final bool isFounder;
  final bool isCollaborator;
  final bool isAdmin;
  final bool isVerified;

  factory AdminUser.fromMap(Map<String, dynamic> map) {
    return AdminUser(
      id: map['id'] as String,
      username: map['username'] as String? ?? 'usuario',
      displayName: map['display_name'] as String? ?? 'Usuário RareGister',
      isFounder: map['is_founder'] as bool? ?? false,
      isCollaborator: map['is_collaborator'] as bool? ?? false,
      isAdmin: map['is_admin'] as bool? ?? false,
      isVerified: map['is_verified'] as bool? ?? false,
    );
  }
}

class AdminReport {
  const AdminReport({
    required this.id,
    required this.userId,
    required this.postId,
    required this.reason,
    required this.status,
    required this.createdAt,
    required this.reporterName,
    required this.postTitle,
    required this.postStatus,
  });

  final String id;
  final String userId;
  final String postId;
  final String reason;
  final String status;
  final DateTime createdAt;
  final String reporterName;
  final String postTitle;
  final String postStatus;

  factory AdminReport.fromMap(Map<String, dynamic> map) {
    final reporter = (map['reporter'] as Map?)?.cast<String, dynamic>();
    final post = (map['post'] as Map?)?.cast<String, dynamic>();
    final make = post?['make'] as String? ?? 'Publicação';
    final model = post?['model'] as String? ?? '';
    final year = post?['year'];
    final title = [
      make,
      model,
      if (year != null) '$year',
    ].where((part) => part.trim().isNotEmpty).join(' ');

    return AdminReport(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      postId: map['post_id'] as String,
      reason: map['reason'] as String? ?? '',
      status: map['status'] as String? ?? 'open',
      createdAt: DateTime.parse(map['created_at'] as String),
      reporterName: reporter?['username'] as String? ??
          reporter?['display_name'] as String? ??
          'Usuário',
      postTitle: title,
      postStatus: post?['status'] as String? ?? 'active',
    );
  }
}

class AdminBoost {
  const AdminBoost({
    required this.id,
    required this.userId,
    required this.businessName,
    required this.category,
    required this.title,
    required this.status,
    required this.targetUrl,
    required this.planAmount,
    required this.expiresAt,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String businessName;
  final String category;
  final String title;
  final String status;
  final String targetUrl;
  final int planAmount;
  final DateTime expiresAt;
  final DateTime createdAt;

  factory AdminBoost.fromMap(Map<String, dynamic> map) {
    return AdminBoost(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      businessName: map['business_name'] as String? ?? 'Anunciante',
      category: map['category'] as String? ?? 'Outro',
      title: map['title'] as String? ?? 'Anúncio',
      status: map['status'] as String? ?? 'active',
      targetUrl: map['target_url'] as String? ?? '',
      planAmount: map['plan_amount'] as int? ?? 0,
      expiresAt: DateTime.parse(map['expires_at'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class AdminEvent {
  const AdminEvent({
    required this.id,
    required this.userId,
    required this.title,
    required this.city,
    required this.state,
    required this.status,
    required this.startsAt,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String city;
  final String state;
  final String status;
  final DateTime startsAt;
  final DateTime createdAt;

  factory AdminEvent.fromMap(Map<String, dynamic> map) {
    return AdminEvent(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String? ?? 'Evento',
      city: map['city'] as String? ?? '',
      state: map['state'] as String? ?? '',
      status: map['status'] as String? ?? 'active',
      startsAt: DateTime.parse(map['starts_at'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class AdminRepository {
  final _client = SupabaseService.client;

  Future<AdminDashboard> dashboard() async {
    final results = await Future.wait([
      _count('profiles'),
      _count('posts',
          column: 'id', filter: (query) => query.eq('status', 'active')),
      _count('reports', filter: (query) => query.eq('status', 'open')),
      _count('boost_requests', filter: (query) => query.eq('status', 'active')),
      _count(
        'car_events',
        filter: (query) => query
            .eq('status', 'active')
            .gte('starts_at', DateTime.now().toUtc().toIso8601String()),
      ),
    ]);

    final lists = await Future.wait([
      _reports(),
      _boosts(),
      _events(),
    ]);

    return AdminDashboard(
      stats: AdminStats(
        users: results[0],
        posts: results[1],
        openReports: results[2],
        activeBoosts: results[3],
        upcomingEvents: results[4],
      ),
      reports: lists[0].cast<AdminReport>(),
      boosts: lists[1].cast<AdminBoost>(),
      events: lists[2].cast<AdminEvent>(),
    );
  }

  Future<void> reviewReport(String reportId, {required bool hidePost}) async {
    await NetworkTimeout.run(
      _client.rpc(
        'admin_review_report',
        params: {'report_uuid': reportId, 'hide_post': hidePost},
      ),
      message: 'Não foi possível revisar a denúncia agora.',
    );
  }

  Future<void> dismissReport(String reportId) async {
    await NetworkTimeout.run(
      _client.rpc('admin_dismiss_report', params: {'report_uuid': reportId}),
      message: 'Não foi possível dispensar a denúncia agora.',
    );
  }

  Future<void> rejectBoost(String boostId) async {
    await NetworkTimeout.run(
      _client.rpc('admin_reject_boost', params: {'boost_uuid': boostId}),
      message: 'Não foi possível recusar o anúncio agora.',
    );
  }

  Future<void> expireBoost(String boostId) async {
    await NetworkTimeout.run(
      _client.rpc('admin_expire_boost', params: {'boost_uuid': boostId}),
      message: 'Não foi possível expirar o anúncio agora.',
    );
  }

  Future<void> cancelEvent(String eventId) async {
    await NetworkTimeout.run(
      _client.rpc('admin_cancel_event', params: {'event_uuid': eventId}),
      message: 'Não foi possível cancelar o evento agora.',
    );
  }

  Future<List<AdminUser>> searchUsers(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 2) return [];
    final safeQuery = query.replaceAll(',', ' ').replaceAll('%', '');
    final data = await NetworkTimeout.run(
      _client
          .from('profiles')
          .select(
            'id, username, display_name, is_founder, is_collaborator, is_admin, is_verified',
          )
          .or('username.ilike.%$safeQuery%,display_name.ilike.%$safeQuery%')
          .order('username')
          .limit(20),
      message: 'Não foi possível buscar usuários agora.',
    );
    return data.map(AdminUser.fromMap).toList();
  }

  Future<void> setCollaborator({
    required String userId,
    required bool enabled,
  }) async {
    await NetworkTimeout.run(
      _client.rpc(
        'admin_set_collaborator',
        params: {'target_uuid': userId, 'enabled': enabled},
      ),
      message: 'Não foi possível atualizar o selo de colaborador.',
    );
  }

  Future<int> _count(
    String table, {
    String column = 'id',
    dynamic Function(dynamic query)? filter,
  }) async {
    var query = _client.from(table).select(column);
    if (filter != null) query = filter(query);
    final data = await NetworkTimeout.run(
      query.limit(10000),
      message: 'Não foi possível carregar os dados administrativos.',
    );
    return data.length;
  }

  Future<List<AdminReport>> _reports() async {
    final data = await NetworkTimeout.run(
      _client
          .from('reports')
          .select(
            '*, reporter:profiles!reports_user_id_fkey(username, display_name), '
            'post:posts!reports_post_id_fkey(id, make, model, year, status)',
          )
          .eq('status', 'open')
          .order('created_at', ascending: false)
          .limit(20),
      message: 'Não foi possível carregar denúncias.',
    );
    return data.map(AdminReport.fromMap).toList();
  }

  Future<List<AdminBoost>> _boosts() async {
    final data = await NetworkTimeout.run(
      _client
          .from('boost_requests')
          .select()
          .inFilter('status', ['active', 'pending_payment'])
          .order('created_at', ascending: false)
          .limit(20),
      message: 'Não foi possível carregar anúncios.',
    );
    return data.map(AdminBoost.fromMap).toList();
  }

  Future<List<AdminEvent>> _events() async {
    final data = await NetworkTimeout.run(
      _client
          .from('car_events')
          .select()
          .eq('status', 'active')
          .order('starts_at')
          .limit(20),
      message: 'Não foi possível carregar eventos.',
    );
    return data.map(AdminEvent.fromMap).toList();
  }
}
