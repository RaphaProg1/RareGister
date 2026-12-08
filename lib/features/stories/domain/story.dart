import 'package:equatable/equatable.dart';

import '../../profile/domain/profile.dart';

class Story extends Equatable {
  const Story({
    required this.id,
    required this.userId,
    required this.imageUrl,
    required this.imagePath,
    required this.mediaType,
    this.caption,
    required this.createdAt,
    required this.expiresAt,
    this.profile,
  });

  final String id;
  final String userId;
  final String imageUrl;
  final String imagePath;
  final String mediaType;
  final String? caption;
  final DateTime createdAt;
  final DateTime expiresAt;
  final Profile? profile;

  factory Story.fromMap(Map<String, dynamic> map) {
    final rawProfile = map['profile'] ?? map['profiles'];
    return Story(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      imageUrl: map['image_url'] as String,
      imagePath: map['image_path'] as String,
      mediaType: map['media_type'] as String? ?? 'image',
      caption: map['caption'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      expiresAt: DateTime.parse(map['expires_at'] as String),
      profile: rawProfile == null
          ? null
          : Profile.fromMap((rawProfile as Map).cast<String, dynamic>()),
    );
  }

  bool get isVideo => mediaType == 'video';

  @override
  List<Object?> get props => [
        id,
        userId,
        imageUrl,
        mediaType,
        caption,
        expiresAt,
        profile,
      ];
}
