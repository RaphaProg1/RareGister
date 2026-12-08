import 'package:equatable/equatable.dart';

class BoostRequest extends Equatable {
  const BoostRequest({
    required this.id,
    required this.userId,
    this.postId,
    required this.businessName,
    required this.category,
    required this.title,
    required this.body,
    this.mediaUrl,
    required this.mediaType,
    required this.targetUrl,
    required this.ctaLabel,
    required this.planAmount,
    required this.visibilityWeight,
    required this.status,
    required this.startsAt,
    required this.expiresAt,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String? postId;
  final String businessName;
  final String category;
  final String title;
  final String body;
  final String? mediaUrl;
  final String mediaType;
  final String targetUrl;
  final String ctaLabel;
  final int planAmount;
  final int visibilityWeight;
  final String status;
  final DateTime startsAt;
  final DateTime expiresAt;
  final DateTime createdAt;

  factory BoostRequest.fromMap(Map<String, dynamic> map) {
    return BoostRequest(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      postId: map['post_id'] as String?,
      businessName: map['business_name'] as String? ?? '',
      category: map['category'] as String? ?? 'Outro',
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      mediaUrl: map['media_url'] as String?,
      mediaType: map['media_type'] as String? ?? 'image',
      targetUrl: map['target_url'] as String? ?? '',
      ctaLabel: map['cta_label'] as String? ?? 'Saiba mais',
      planAmount: map['plan_amount'] as int? ?? 0,
      visibilityWeight: map['visibility_weight'] as int? ?? 0,
      status: map['status'] as String? ?? 'pending',
      startsAt: DateTime.parse(map['starts_at'] as String),
      expiresAt: DateTime.parse(map['expires_at'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  String get statusLabel => switch (status) {
        'active' => 'Ativo',
        'pending_payment' => 'Pendente',
        'expired' => 'Expirado',
        'rejected' => 'Recusado',
        _ => 'Em análise',
      };

  bool get isVideo => mediaType == 'video';

  @override
  List<Object?> get props => [
        id,
        userId,
        postId,
        businessName,
        title,
        mediaUrl,
        targetUrl,
        planAmount,
        status,
      ];
}
