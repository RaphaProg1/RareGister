import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../../../core/utils/upload_validator.dart';
import '../domain/boost_request.dart';

class PickedBoostMedia {
  const PickedBoostMedia({
    required this.fileName,
    required this.bytes,
  });

  final String fileName;
  final Uint8List bytes;

  String get mediaType => UploadValidator.isVideo(fileName) ? 'video' : 'image';
}

class CreateBoostInput {
  const CreateBoostInput({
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
  });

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

  Map<String, dynamic> toMap(String userId) => {
        'user_id': userId,
        'post_id': postId,
        'business_name': businessName.trim(),
        'category': category,
        'title': title.trim(),
        'body': body.trim(),
        'media_url': _blankToNull(mediaUrl),
        'media_type': mediaType,
        'target_url': targetUrl.trim(),
        'cta_label': ctaLabel.trim().isEmpty ? 'Saiba mais' : ctaLabel.trim(),
        'plan_amount': planAmount,
        'visibility_weight': visibilityWeight,
        'status': planAmount == 0 ? 'active' : 'pending_payment',
      };

  Map<String, dynamic> toUpdateMap() => {
        'business_name': businessName.trim(),
        'category': category,
        'title': title.trim(),
        'body': body.trim(),
        'media_url': _blankToNull(mediaUrl),
        'media_type': mediaType,
        'target_url': targetUrl.trim(),
        'cta_label': ctaLabel.trim().isEmpty ? 'Saiba mais' : ctaLabel.trim(),
        'plan_amount': planAmount,
        'visibility_weight': visibilityWeight,
        'status': planAmount == 0 ? 'active' : 'pending_payment',
      };
}

class BoostRepository {
  SupabaseClient get _client => SupabaseService.client;

  Future<List<BoostRequest>> mine(String userId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('boost_requests')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false),
      message: 'Não foi possível carregar seus anúncios.',
    );
    return data.map(BoostRequest.fromMap).toList();
  }

  Future<List<BoostRequest>> activeForFeed() async {
    final data = await NetworkTimeout.run(
      _client
          .from('boost_requests')
          .select()
          .eq('status', 'active')
          .gt('expires_at', DateTime.now().toUtc().toIso8601String())
          .order('visibility_weight', ascending: false)
          .order('created_at', ascending: false)
          .limit(20),
      message: 'Não foi possível carregar anúncios do feed.',
    );
    return data.map(BoostRequest.fromMap).toList();
  }

  Future<void> create(
    String userId,
    CreateBoostInput input, {
    PickedBoostMedia? media,
  }) async {
    String? uploadedPath;
    var finalInput = input;

    if (media != null) {
      final validation = UploadValidator.validate(
        fileName: media.fileName,
        bytes: media.bytes.length,
        currentCount: 0,
      );
      if (validation != null) throw Exception(validation);

      final ext =
          p.extension(media.fileName).replaceFirst('.', '').toLowerCase();
      final uploadBytes = media.mediaType == 'video'
          ? media.bytes
          : await FlutterImageCompress.compressWithList(
              media.bytes,
              minWidth: 1600,
              minHeight: 1600,
              quality: 84,
            );
      uploadedPath = '$userId/ads/${const Uuid().v4()}.$ext';
      await NetworkTimeout.run(
        _client.storage.from('post-images').uploadBinary(
              uploadedPath,
              uploadBytes,
              fileOptions: FileOptions(contentType: _contentType(ext)),
            ),
        message: 'O upload da mídia do anúncio demorou demais.',
      );
      finalInput = CreateBoostInput(
        postId: input.postId,
        businessName: input.businessName,
        category: input.category,
        title: input.title,
        body: input.body,
        mediaUrl:
            _client.storage.from('post-images').getPublicUrl(uploadedPath),
        mediaType: media.mediaType,
        targetUrl: input.targetUrl,
        ctaLabel: input.ctaLabel,
        planAmount: input.planAmount,
        visibilityWeight: input.visibilityWeight,
      );
    }

    try {
      await NetworkTimeout.run(
        _client.from('boost_requests').insert(finalInput.toMap(userId)),
        message: 'Não foi possível solicitar o turbinamento agora.',
      );
    } catch (_) {
      if (uploadedPath != null) {
        await _client.storage.from('post-images').remove([uploadedPath]);
      }
      rethrow;
    }
  }

  Future<void> update(
    String userId,
    String boostId,
    CreateBoostInput input, {
    PickedBoostMedia? media,
  }) async {
    String? uploadedPath;
    var finalInput = input;

    if (media != null) {
      uploadedPath = await _uploadMedia(userId, media);
      finalInput = CreateBoostInput(
        postId: input.postId,
        businessName: input.businessName,
        category: input.category,
        title: input.title,
        body: input.body,
        mediaUrl:
            _client.storage.from('post-images').getPublicUrl(uploadedPath),
        mediaType: media.mediaType,
        targetUrl: input.targetUrl,
        ctaLabel: input.ctaLabel,
        planAmount: input.planAmount,
        visibilityWeight: input.visibilityWeight,
      );
    }

    try {
      await NetworkTimeout.run(
        _client
            .from('boost_requests')
            .update(finalInput.toUpdateMap())
            .eq('id', boostId)
            .eq('user_id', userId),
        message: 'Não foi possível atualizar o anúncio agora.',
      );
    } catch (_) {
      if (uploadedPath != null) {
        await _client.storage.from('post-images').remove([uploadedPath]);
      }
      rethrow;
    }
  }

  Future<void> delete(String userId, String boostId) async {
    await NetworkTimeout.run(
      _client
          .from('boost_requests')
          .delete()
          .eq('id', boostId)
          .eq('user_id', userId),
      message: 'Não foi possível remover o anúncio agora.',
    );
  }

  Future<String> _uploadMedia(String userId, PickedBoostMedia media) async {
    final validation = UploadValidator.validate(
      fileName: media.fileName,
      bytes: media.bytes.length,
      currentCount: 0,
    );
    if (validation != null) throw Exception(validation);

    final ext = p.extension(media.fileName).replaceFirst('.', '').toLowerCase();
    final uploadBytes = media.mediaType == 'video'
        ? media.bytes
        : await FlutterImageCompress.compressWithList(
            media.bytes,
            minWidth: 1600,
            minHeight: 1600,
            quality: 84,
          );
    final path = '$userId/ads/${const Uuid().v4()}.$ext';
    await NetworkTimeout.run(
      _client.storage.from('post-images').uploadBinary(
            path,
            uploadBytes,
            fileOptions: FileOptions(contentType: _contentType(ext)),
          ),
      message: 'O upload da mídia do anúncio demorou demais.',
    );
    return path;
  }

  String _contentType(String ext) => ext == 'jpg' || ext == 'jpeg'
      ? 'image/jpeg'
      : ext == 'mp4'
          ? 'video/mp4'
          : ext == 'mov'
              ? 'video/quicktime'
              : ext == 'webm'
                  ? 'video/webm'
                  : 'image/$ext';
}

String? _blankToNull(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? null : text;
}
