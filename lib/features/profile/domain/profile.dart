import 'package:equatable/equatable.dart';

class Profile extends Equatable {
  const Profile({
    required this.id,
    required this.username,
    required this.displayName,
    this.bio,
    this.avatarUrl,
    this.city,
    this.state,
    required this.createdAt,
    required this.level,
    required this.xp,
    required this.postsCount,
    required this.followersCount,
    required this.followingCount,
    required this.spotsCount,
    required this.isAdmin,
    required this.isVerifiedByAdmin,
    required this.isFounder,
    required this.isCollaborator,
  });

  final String id;
  final String username;
  final String displayName;
  final String? bio;
  final String? avatarUrl;
  final String? city;
  final String? state;
  final DateTime createdAt;
  final int level;
  final int xp;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final int spotsCount;
  final bool isAdmin;
  final bool isVerifiedByAdmin;
  final bool isFounder;
  final bool isCollaborator;

  bool get isVerified =>
      isAdmin || isVerifiedByAdmin || postsCount >= 100 || spotsCount >= 100;

  bool get hasSpecialBadge => isFounder || isCollaborator;

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      username: map['username'] as String? ?? 'usuario',
      displayName: map['display_name'] as String? ?? 'Usuário RareGister',
      bio: map['bio'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      city: map['city'] as String?,
      state: map['state'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      level: map['level'] as int? ?? 1,
      xp: map['xp'] as int? ?? 0,
      postsCount: map['posts_count'] as int? ?? 0,
      followersCount: map['followers_count'] as int? ?? 0,
      followingCount: map['following_count'] as int? ?? 0,
      spotsCount: map['spots_count'] as int? ?? 0,
      isAdmin: map['is_admin'] as bool? ?? false,
      isVerifiedByAdmin: map['is_verified'] as bool? ?? false,
      isFounder: map['is_founder'] as bool? ?? false,
      isCollaborator: map['is_collaborator'] as bool? ?? false,
    );
  }

  Map<String, dynamic> editableMap() => {
        'username': username.toLowerCase(),
        'display_name': displayName,
        'bio': bio,
        'city': city,
        'state': state,
        'avatar_url': avatarUrl,
      };

  Profile copyWith({
    String? username,
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? city,
    String? state,
  }) {
    return Profile(
      id: id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      city: city ?? this.city,
      state: state ?? this.state,
      createdAt: createdAt,
      level: level,
      xp: xp,
      postsCount: postsCount,
      followersCount: followersCount,
      followingCount: followingCount,
      spotsCount: spotsCount,
      isAdmin: isAdmin,
      isVerifiedByAdmin: isVerifiedByAdmin,
      isFounder: isFounder,
      isCollaborator: isCollaborator,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        displayName,
        bio,
        avatarUrl,
        city,
        state,
        level,
        xp,
        postsCount,
        followersCount,
        followingCount,
        spotsCount,
        isAdmin,
        isVerifiedByAdmin,
        isFounder,
        isCollaborator,
      ];
}

class AchievementAward extends Equatable {
  const AchievementAward({
    required this.id,
    required this.userId,
    required this.periodType,
    required this.periodStart,
    required this.category,
    required this.rank,
    required this.label,
    required this.xpReward,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String periodType;
  final DateTime periodStart;
  final String category;
  final int rank;
  final String label;
  final int xpReward;
  final DateTime createdAt;

  bool get isMonthly => periodType == 'monthly';

  String get periodLabel => isMonthly ? 'Mensal' : 'Semanal';

  String get categoryLabel {
    return switch (category) {
      'top_spotter' => 'Top avistador',
      'top_liked' => 'Mais curtido',
      'top_commenter' => 'Comentarista',
      'community_builder' => 'Comunidade',
      _ => 'Conquista',
    };
  }

  factory AchievementAward.fromMap(Map<String, dynamic> map) {
    return AchievementAward(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      periodType: map['period_type'] as String,
      periodStart: DateTime.parse(map['period_start'] as String),
      category: map['category'] as String,
      rank: map['rank'] as int? ?? 1,
      label: map['label'] as String? ?? 'Selo RareGister',
      xpReward: map['xp_reward'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        periodType,
        periodStart,
        category,
        rank,
        label,
        xpReward,
        createdAt,
      ];
}
