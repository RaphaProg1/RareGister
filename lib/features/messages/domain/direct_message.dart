import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../profile/domain/profile.dart';

class DirectMessage extends Equatable {
  const DirectMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.attachmentPath,
    this.attachmentUrl,
    this.attachmentName,
    this.attachmentMimeType,
    this.attachmentSizeBytes,
    this.attachmentKind,
    this.sender,
    this.receiver,
  });

  final String id;
  final String senderId;
  final String receiverId;
  final String body;
  final bool isRead;
  final DateTime createdAt;
  final String? attachmentPath;
  final String? attachmentUrl;
  final String? attachmentName;
  final String? attachmentMimeType;
  final int? attachmentSizeBytes;
  final String? attachmentKind;
  final Profile? sender;
  final Profile? receiver;

  factory DirectMessage.fromMap(Map<String, dynamic> map) {
    return DirectMessage(
      id: map['id'] as String,
      senderId: map['sender_id'] as String,
      receiverId: map['receiver_id'] as String,
      body: map['body'] as String? ?? '',
      isRead: map['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
      attachmentPath: map['attachment_path'] as String?,
      attachmentName: map['attachment_name'] as String?,
      attachmentMimeType: map['attachment_mime_type'] as String?,
      attachmentSizeBytes: map['attachment_size_bytes'] as int?,
      attachmentKind: map['attachment_kind'] as String?,
      sender: _profile(map['sender']),
      receiver: _profile(map['receiver']),
    );
  }

  DirectMessage copyWith({String? attachmentUrl}) {
    return DirectMessage(
      id: id,
      senderId: senderId,
      receiverId: receiverId,
      body: body,
      isRead: isRead,
      createdAt: createdAt,
      attachmentPath: attachmentPath,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      attachmentName: attachmentName,
      attachmentMimeType: attachmentMimeType,
      attachmentSizeBytes: attachmentSizeBytes,
      attachmentKind: attachmentKind,
      sender: sender,
      receiver: receiver,
    );
  }

  bool get hasAttachment =>
      attachmentPath != null && attachmentPath!.isNotEmpty;
  bool get isAttachmentImage => attachmentKind == 'image';
  bool get isAttachmentVideo => attachmentKind == 'video';

  Profile? otherProfile(String viewerId) {
    return senderId == viewerId ? receiver : sender;
  }

  @override
  List<Object?> get props => [
        id,
        senderId,
        receiverId,
        body,
        isRead,
        createdAt,
        attachmentPath,
        attachmentUrl,
        attachmentName,
        attachmentMimeType,
        attachmentSizeBytes,
        attachmentKind,
      ];
}

class MessagePreview extends Equatable {
  const MessagePreview({
    required this.profile,
    required this.lastMessage,
    required this.unreadCount,
  });

  final Profile profile;
  final DirectMessage lastMessage;
  final int unreadCount;

  @override
  List<Object?> get props => [profile, lastMessage, unreadCount];
}

Profile? _profile(Object? raw) {
  if (raw == null) return null;
  return Profile.fromMap((raw as Map).cast<String, dynamic>());
}

class MessageAttachmentDraft {
  const MessageAttachmentDraft({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
    required this.kind,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
  final String kind;

  int get sizeBytes => bytes.length;
}
