import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../domain/direct_message.dart';

class MessageRepository {
  static const _select =
      '*, sender:profiles!direct_messages_sender_id_fkey(*), receiver:profiles!direct_messages_receiver_id_fkey(*)';

  SupabaseClient get _client => SupabaseService.client;

  Future<List<MessagePreview>> inbox(String userId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('direct_messages')
          .select(_select)
          .or('sender_id.eq.$userId,receiver_id.eq.$userId')
          .order('created_at', ascending: false)
          .limit(100),
      message: 'As mensagens demoraram demais para responder.',
    );
    final grouped = <String, List<DirectMessage>>{};
    for (final row in data) {
      final message = DirectMessage.fromMap(row);
      final otherId =
          message.senderId == userId ? message.receiverId : message.senderId;
      grouped.putIfAbsent(otherId, () => []).add(message);
    }

    final previews = <MessagePreview>[];
    for (final messages in grouped.values) {
      final last = messages.first;
      final profile = last.otherProfile(userId);
      if (profile == null) continue;
      previews.add(
        MessagePreview(
          profile: profile,
          lastMessage: last,
          unreadCount: messages
              .where((item) => item.receiverId == userId && !item.isRead)
              .length,
        ),
      );
    }
    return previews;
  }

  Future<List<DirectMessage>> thread(String userId, String otherId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('direct_messages')
          .select(_select)
          .or(
            'and(sender_id.eq.$userId,receiver_id.eq.$otherId),and(sender_id.eq.$otherId,receiver_id.eq.$userId)',
          )
          .order('created_at', ascending: true),
      message: 'A conversa demorou demais para responder.',
    );
    final messages = data.map(DirectMessage.fromMap).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return _withSignedAttachmentUrls(messages);
  }

  Future<void> send({
    required String senderId,
    required String receiverId,
    required String body,
    MessageAttachmentDraft? attachment,
  }) async {
    final trimmedBody = body.trim();
    if (trimmedBody.isEmpty && attachment == null) {
      throw const AppException('Escreva uma mensagem ou anexe um arquivo.');
    }

    String? uploadedPath;
    try {
      if (attachment != null) {
        uploadedPath = await _uploadAttachment(
          senderId: senderId,
          receiverId: receiverId,
          attachment: attachment,
        );
      }

      await NetworkTimeout.run(
        _client.from('direct_messages').insert({
          'sender_id': senderId,
          'receiver_id': receiverId,
          'body': trimmedBody,
          if (attachment != null) ...{
            'attachment_path': uploadedPath,
            'attachment_name': attachment.fileName,
            'attachment_mime_type': attachment.mimeType,
            'attachment_size_bytes': attachment.sizeBytes,
            'attachment_kind': attachment.kind,
          },
        }),
        message: 'Não foi possível enviar a mensagem agora.',
      );
    } catch (_) {
      if (uploadedPath != null) {
        await _client.storage.from('message-files').remove([uploadedPath]);
      }
      rethrow;
    }
  }

  Future<void> markThreadRead(String otherId) async {
    await NetworkTimeout.run(
      _client.rpc(
        'mark_direct_thread_read',
        params: {'other_uuid': otherId},
      ),
      message: 'Não foi possível marcar a conversa como lida.',
    );
  }

  Future<String> _uploadAttachment({
    required String senderId,
    required String receiverId,
    required MessageAttachmentDraft attachment,
  }) async {
    final ext = _extension(attachment.fileName);
    if (!_allowedExtensions.contains(ext)) {
      throw const AppException(
        'Formato não permitido. Use imagem, vídeo, PDF ou TXT.',
      );
    }
    if (attachment.sizeBytes > _maxAttachmentBytes) {
      throw const AppException('Arquivo muito grande. Limite de 25 MB.');
    }
    final path = '$senderId/dm/$receiverId/${const Uuid().v4()}.$ext';
    await NetworkTimeout.run(
      _client.storage.from('message-files').uploadBinary(
            path,
            attachment.bytes,
            fileOptions: FileOptions(contentType: attachment.mimeType),
          ),
      message: 'O upload do anexo demorou demais.',
    );
    return path;
  }

  Future<List<DirectMessage>> _withSignedAttachmentUrls(
    List<DirectMessage> messages,
  ) async {
    final result = <DirectMessage>[];
    for (final message in messages) {
      if (!message.hasAttachment) {
        result.add(message);
        continue;
      }
      try {
        final url = await _client.storage
            .from('message-files')
            .createSignedUrl(message.attachmentPath!, 60 * 60);
        result.add(message.copyWith(attachmentUrl: url));
      } catch (_) {
        result.add(message);
      }
    }
    return result;
  }

  static const _maxAttachmentBytes = 25 * 1024 * 1024;
  static const _allowedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'mp4',
    'mov',
    'webm',
    'pdf',
    'txt',
  };

  static String _extension(String fileName) {
    final parts = fileName.split('.');
    if (parts.length < 2) return '';
    return parts.last.toLowerCase();
  }
}
