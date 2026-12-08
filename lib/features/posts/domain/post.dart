import 'package:equatable/equatable.dart';

import '../../profile/domain/profile.dart';

class PostImage extends Equatable {
  const PostImage({
    required this.id,
    required this.url,
    required this.position,
    required this.mediaType,
  });

  final String id;
  final String url;
  final int position;
  final String mediaType;

  bool get isVideo => mediaType == 'video';

  factory PostImage.fromMap(Map<String, dynamic> map) {
    return PostImage(
      id: map['id'] as String,
      url: map['url'] as String,
      position: map['position'] as int? ?? 0,
      mediaType: map['media_type'] as String? ?? 'image',
    );
  }

  @override
  List<Object?> get props => [id, url, position, mediaType];
}

class CarPost extends Equatable {
  const CarPost({
    required this.id,
    required this.userId,
    required this.make,
    required this.model,
    this.year,
    required this.category,
    required this.rarity,
    this.description,
    this.city,
    this.state,
    this.latitude,
    this.longitude,
    this.sightedAt,
    required this.createdAt,
    required this.likesCount,
    required this.commentsCount,
    required this.savesCount,
    required this.isLiked,
    required this.isSaved,
    required this.images,
    required this.isForSale,
    required this.isSold,
    this.salePhone,
    this.profile,
  });

  final String id;
  final String userId;
  final String make;
  final String model;
  final int? year;
  final String category;
  final String rarity;
  final String? description;
  final String? city;
  final String? state;
  final double? latitude;
  final double? longitude;
  final DateTime? sightedAt;
  final DateTime createdAt;
  final int likesCount;
  final int commentsCount;
  final int savesCount;
  final bool isLiked;
  final bool isSaved;
  final List<PostImage> images;
  final bool isForSale;
  final bool isSold;
  final String? salePhone;
  final Profile? profile;

  factory CarPost.fromMap(Map<String, dynamic> map, {String? viewerId}) {
    final imagesData = (map['post_images'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()
        .map(PostImage.fromMap)
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    final likes =
        (map['likes'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final saves = (map['saved_posts'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return CarPost(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      make: map['make'] as String,
      model: map['model'] as String,
      year: map['year'] as int?,
      category: map['category'] as String,
      rarity: map['rarity'] as String,
      description: map['description'] as String?,
      city: map['city'] as String?,
      state: map['state'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      sightedAt: DateTime.tryParse(
        map['sighted_at'] as String? ?? '',
      ),
      createdAt: DateTime.parse(map['created_at'] as String),
      likesCount: map['likes_count'] as int? ?? 0,
      commentsCount: map['comments_count'] as int? ?? 0,
      savesCount: map['saves_count'] as int? ?? 0,
      isLiked:
          viewerId != null && likes.any((like) => like['user_id'] == viewerId),
      isSaved:
          viewerId != null && saves.any((save) => save['user_id'] == viewerId),
      images: imagesData,
      isForSale: map['is_for_sale'] as bool? ?? false,
      isSold: map['is_sold'] as bool? ?? false,
      salePhone: map['sale_phone'] as String?,
      profile: _profileFromMap(map),
    );
  }

  String get title => year == null ? '$make $model' : '$make $model $year';

  @override
  List<Object?> get props => [
        id,
        userId,
        make,
        model,
        year,
        category,
        rarity,
        sightedAt,
        likesCount,
        commentsCount,
        savesCount,
        isLiked,
        isSaved,
        images,
        isForSale,
        isSold,
        salePhone,
      ];
}

class Comment extends Equatable {
  const Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.body,
    required this.createdAt,
    this.parentCommentId,
    required this.isPinned,
    this.pinnedAt,
    required this.likesCount,
    required this.isLiked,
    this.profile,
  });

  final String id;
  final String postId;
  final String userId;
  final String body;
  final DateTime createdAt;
  final String? parentCommentId;
  final bool isPinned;
  final DateTime? pinnedAt;
  final int likesCount;
  final bool isLiked;
  final Profile? profile;

  factory Comment.fromMap(Map<String, dynamic> map, {String? viewerId}) {
    final likes = (map['comment_likes'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    return Comment(
      id: map['id'] as String,
      postId: map['post_id'] as String,
      userId: map['user_id'] as String,
      body: map['body'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      parentCommentId: map['parent_comment_id'] as String?,
      isPinned: map['is_pinned'] as bool? ?? false,
      pinnedAt: DateTime.tryParse(map['pinned_at'] as String? ?? ''),
      likesCount: map['likes_count'] as int? ?? 0,
      isLiked:
          viewerId != null && likes.any((like) => like['user_id'] == viewerId),
      profile: _profileFromMap(map),
    );
  }

  @override
  List<Object?> get props => [
        id,
        postId,
        userId,
        body,
        createdAt,
        parentCommentId,
        isPinned,
        pinnedAt,
        likesCount,
        isLiked,
        profile,
      ];
}

Profile? _profileFromMap(Map<String, dynamic> map) {
  final raw = map['profile'] ?? map['profiles'];
  if (raw == null) return null;
  return Profile.fromMap((raw as Map).cast<String, dynamic>());
}
