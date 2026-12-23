import 'package:raregister/l10n/languages.dart';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/raregister_video_player.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/data/auth_providers.dart';
import '../../profile/data/profile_providers.dart';
import '../data/message_providers.dart';
import '../domain/direct_message.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _message = TextEditingController();
  final _scrollController = ScrollController();
  final _picker = ImagePicker();
  MessageAttachmentDraft? _attachment;
  bool _sending = false;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _message.addListener(_refreshSendState);
    Future.microtask(_markRead);
  }

  @override
  void dispose() {
    _message.removeListener(_refreshSendState);
    _message.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _refreshSendState() {
    if (mounted) setState(() {});
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _markRead() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    await ref.read(messageRepositoryProvider).markThreadRead(widget.userId);
    ref.invalidate(inboxProvider);
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if ((text.isEmpty && _attachment == null) || _sending) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    setState(() => _sending = true);
    try {
      await ref.read(messageRepositoryProvider).send(
            senderId: user.id,
            receiverId: widget.userId,
            body: text,
            attachment: _attachment,
          );
      _message.clear();
      setState(() => _attachment = null);
      ref.invalidate(messageThreadProvider(widget.userId));
      ref.invalidate(inboxProvider);
      _scrollToBottom();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyError(error))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _pickAttachment() async {
    if (_picking || _sending) return;
    final action = await showModalBottomSheet<_AttachmentAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image_rounded),
              title: const Text('Foto da galeria'),
              onTap: () =>
                  Navigator.pop(context, _AttachmentAction.galleryImage),
            ),
            ListTile(
              leading: const Icon(Icons.videocam_rounded),
              title: const Text('Vídeo da galeria'),
              onTap: () =>
                  Navigator.pop(context, _AttachmentAction.galleryVideo),
            ),
            ListTile(
              leading: const Icon(Icons.attach_file_rounded),
              title: Text(context.l10n.file),
              subtitle: const Text('Imagem, vídeo, PDF ou TXT até 25 MB'),
              onTap: () => Navigator.pop(context, _AttachmentAction.file),
            ),
          ],
        ),
      ),
    );
    if (action == null) return;
    setState(() => _picking = true);
    try {
      switch (action) {
        case _AttachmentAction.galleryImage:
          final file = await _picker.pickImage(
            source: ImageSource.gallery,
            imageQuality: 88,
          );
          if (file != null) await _setXFileAttachment(file, kind: 'image');
          break;
        case _AttachmentAction.galleryVideo:
          final file = await _picker.pickVideo(source: ImageSource.gallery);
          if (file != null) await _setXFileAttachment(file, kind: 'video');
          break;
        case _AttachmentAction.file:
          await _setPickedFileAttachment();
          break;
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyError(error))));
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _setXFileAttachment(XFile file, {required String kind}) async {
    final bytes = await file.readAsBytes();
    _setAttachment(
      MessageAttachmentDraft(
        bytes: bytes,
        fileName: file.name,
        mimeType: _mimeType(file.name, kind),
        kind: kind,
      ),
    );
  }

  Future<void> _setPickedFileAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions.toList(),
      withData: true,
    );
    final file = result?.files.single;
    if (file == null) return;
    final path = file.path;
    if (file.bytes == null && path == null) {
      throw Exception('Não foi possível ler esse arquivo.');
    }
    final bytes = file.bytes ?? await File(path!).readAsBytes();
    final kind = _kindForName(file.name);
    _setAttachment(
      MessageAttachmentDraft(
        bytes: bytes,
        fileName: file.name,
        mimeType: _mimeType(file.name, kind),
        kind: kind,
      ),
    );
  }

  void _setAttachment(MessageAttachmentDraft draft) {
    final error = _validateAttachment(draft);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    setState(() => _attachment = draft);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileByIdProvider(widget.userId));
    final messages = ref.watch(messageThreadProvider(widget.userId));
    final user = ref.watch(currentUserProvider);
    final canSend =
        !_sending && (_message.text.trim().isNotEmpty || _attachment != null);
    return Scaffold(
      appBar: AppBar(
        title: profile.maybeWhen(
          data: (value) => Text('@${value.username}'),
          orElse: () => Text(context.l10n.message),
        ),
        actions: const [FeedHomeButton()],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.when(
              loading: () => const SkeletonList(),
              error: (error, _) => ErrorState(
                message:
                    'Não foi possível carregar a conversa.\n${friendlyError(error)}',
                onRetry: () =>
                    ref.invalidate(messageThreadProvider(widget.userId)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    title: 'Comece a conversa',
                    message: 'Envie uma mensagem direta para este usuário.',
                  );
                }
                _scrollToBottom();
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final mine = item.senderId == user?.id;
                    return Padding(
                      padding: EdgeInsets.only(
                        top: index == 0 ? 0 : 8,
                        bottom: 4,
                      ),
                      child: Align(
                        alignment: mine
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                          ),
                          child: _MessageBubble(message: item, mine: mine),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_attachment != null)
                    _PendingAttachment(
                      attachment: _attachment!,
                      onRemove: () => setState(() => _attachment = null),
                    ),
                  Row(
                    children: [
                      IconButton.outlined(
                        tooltip: 'Anexar',
                        onPressed:
                            _picking || _sending ? null : _pickAttachment,
                        icon: _picking
                            ? const SizedBox.square(
                                dimension: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.add_rounded),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _message,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: 1000,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: context.l10n.message,
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: context.l10n.send,
                        onPressed: canSend ? _send : null,
                        icon: _sending
                            ? const SizedBox.square(
                                dimension: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.mine});

  final DirectMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final body = message.body.trim();
    final background = mine ? scheme.primary : scheme.surfaceContainerHighest;
    final foreground = mine ? scheme.onPrimary : scheme.onSurface;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(mine ? 18 : 6),
          bottomRight: Radius.circular(mine ? 6 : 18),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(message.hasAttachment ? 8 : 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (message.hasAttachment)
              _AttachmentPreview(message: message, foreground: foreground),
            if (message.hasAttachment && body.isNotEmpty)
              const SizedBox(height: 8),
            if (body.isNotEmpty)
              _LinkedText(
                text: body,
                color: foreground,
                linkColor: mine ? scheme.onPrimary : scheme.primary,
              ),
          ],
        ),
      ),
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({required this.message, required this.foreground});

  final DirectMessage message;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final url = message.attachmentUrl;
    if (url == null || url.isEmpty) {
      return Text(
        'Não foi possível carregar o anexo.',
        style: TextStyle(color: foreground),
      );
    }
    if (message.isAttachmentImage) {
      return GestureDetector(
        onTap: () => _openAttachment(context, message),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: url,
            width: 220,
            height: 220,
            fit: BoxFit.cover,
            placeholder: (_, __) => const SizedBox(
              width: 220,
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (_, __, ___) =>
                const Icon(Icons.broken_image_outlined),
          ),
        ),
      );
    }
    if (message.isAttachmentVideo) {
      return GestureDetector(
        onTap: () => _openAttachment(context, message),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 220,
            height: 220,
            child: RareGisterVideoPlayer(url: url),
          ),
        ),
      );
    }
    return InkWell(
      onTap: () => _launch(Uri.parse(url)),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_drive_file_rounded, color: foreground),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.attachmentName ?? 'Arquivo',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _formatBytes(message.attachmentSizeBytes ?? 0),
                    style: TextStyle(color: foreground.withValues(alpha: 0.78)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _openAttachment(
    BuildContext context,
    DirectMessage message,
  ) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _AttachmentViewer(message: message),
      ),
    );
  }
}

class _AttachmentViewer extends StatelessWidget {
  const _AttachmentViewer({required this.message});

  final DirectMessage message;

  @override
  Widget build(BuildContext context) {
    final url = message.attachmentUrl ?? '';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(message.attachmentName ?? 'Anexo'),
        actions: [
          IconButton(
            tooltip: 'Abrir fora do app',
            onPressed: () => _launch(Uri.parse(url)),
            icon: const Icon(Icons.open_in_new_rounded),
          ),
        ],
      ),
      body: Center(
        child: message.isAttachmentVideo
            ? RareGisterVideoPlayer(url: url, fit: BoxFit.contain)
            : InteractiveViewer(
                minScale: 1,
                maxScale: 4.5,
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  placeholder: (_, __) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white,
                  ),
                ),
              ),
      ),
    );
  }
}

class _LinkedText extends StatelessWidget {
  const _LinkedText({
    required this.text,
    required this.color,
    required this.linkColor,
  });

  final String text;
  final Color color;
  final Color linkColor;

  static final _linkPattern = RegExp(
    r'((https?:\/\/|www\.)[^\s]+)',
    caseSensitive: false,
  );

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in _linkPattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final raw = match.group(0)!;
      final normalized =
          raw.startsWith(RegExp('https?://')) ? raw : 'https://$raw';
      spans.add(
        TextSpan(
          text: raw,
          style: TextStyle(
            color: linkColor,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: linkColor,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => _launch(Uri.parse(normalized)),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    return Text.rich(
      TextSpan(
        style: TextStyle(color: color, height: 1.25),
        children: spans,
      ),
    );
  }
}

class _PendingAttachment extends StatelessWidget {
  const _PendingAttachment({
    required this.attachment,
    required this.onRemove,
  });

  final MessageAttachmentDraft attachment;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(_iconForKind(attachment.kind), color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  attachment.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(_formatBytes(attachment.sizeBytes)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remover anexo',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

enum _AttachmentAction { galleryImage, galleryVideo, file }

const _maxAttachmentBytes = 25 * 1024 * 1024;
const _allowedExtensions = {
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

String? _validateAttachment(MessageAttachmentDraft draft) {
  final ext = _extension(draft.fileName);
  if (!_allowedExtensions.contains(ext)) {
    return 'Formato não permitido. Use imagem, vídeo, PDF ou TXT.';
  }
  if (draft.sizeBytes > _maxAttachmentBytes) {
    return 'Arquivo muito grande. Limite de 25 MB.';
  }
  return null;
}

String _kindForName(String fileName) {
  final ext = _extension(fileName);
  if ({'jpg', 'jpeg', 'png', 'webp'}.contains(ext)) return 'image';
  if ({'mp4', 'mov', 'webm'}.contains(ext)) return 'video';
  return 'file';
}

String _mimeType(String fileName, String kind) {
  final ext = _extension(fileName);
  if (kind == 'image') {
    if (ext == 'jpg') return 'image/jpeg';
    return 'image/$ext';
  }
  if (kind == 'video') {
    if (ext == 'mov') return 'video/quicktime';
    return 'video/$ext';
  }
  if (ext == 'pdf') return 'application/pdf';
  if (ext == 'txt') return 'text/plain';
  return 'application/octet-stream';
}

String _extension(String fileName) {
  final parts = fileName.split('.');
  if (parts.length < 2) return '';
  return parts.last.toLowerCase();
}

IconData _iconForKind(String kind) {
  return switch (kind) {
    'image' => Icons.image_rounded,
    'video' => Icons.play_circle_fill_rounded,
    _ => Icons.insert_drive_file_rounded,
  };
}

String _formatBytes(int bytes) {
  if (bytes <= 0) return '0 KB';
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}

Future<void> _launch(Uri uri) async {
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    throw Exception('Não foi possível abrir o link.');
  }
}
