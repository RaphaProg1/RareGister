import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../../../core/utils/upload_validator.dart';
import '../domain/post.dart';

class CreatePostInput {
  const CreatePostInput({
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
    this.isForSale = false,
    this.isSold = false,
    this.salePhone,
  });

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
  final bool isForSale;
  final bool isSold;
  final String? salePhone;

  Map<String, dynamic> toMap(String userId) => {
        'user_id': userId,
        'make': make.trim(),
        'model': model.trim(),
        'year': year,
        'category': category,
        'rarity': rarity,
        'description': description?.trim(),
        'city': city?.trim(),
        'state': state?.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'sighted_at': (sightedAt ?? DateTime.now()).toUtc().toIso8601String(),
        'is_for_sale': isForSale,
        'is_sold': isForSale && isSold,
        'sale_phone': isForSale ? _digitsOnly(salePhone) : null,
      };
}

String? _digitsOnly(String? value) {
  final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
  return digits.isEmpty ? null : digits;
}

class PickedUpload {
  const PickedUpload({
    required this.fileName,
    required this.bytes,
    required this.mediaType,
  });

  final String fileName;
  final Uint8List bytes;
  final String mediaType;

  bool get isVideo => mediaType == 'video';
}

class PostRepository {
  static const _postSelect =
      '*, profile:profiles!posts_user_id_fkey(*), post_images(*), likes(user_id), saved_posts(user_id)';
  static const _savedPostSelect =
      'posts(*, profile:profiles!posts_user_id_fkey(*), post_images(*), likes(user_id), saved_posts(user_id))';

  SupabaseClient get _client => SupabaseService.client;

  Future<List<CarPost>> feed({required int page, String? highlight}) async {
    final viewerId = _client.auth.currentUser?.id;
    final from = page * AppConstants.pageSize;
    final to = from + AppConstants.pageSize - 1;
    var query =
        _client.from('posts').select(_postSelect).eq('status', 'active');

    if (highlight != null &&
        highlight != 'Perto de você' &&
        highlight != 'Eventos') {
      final category = highlight == 'Clássicos'
          ? 'Classico'
          : highlight == 'Supercarros'
              ? 'Supercarro'
              : highlight == 'Modificados'
                  ? 'Modificado'
                  : highlight;
      query = query.eq('category', category);
    }

    final data = await NetworkTimeout.run(
      query.order('created_at', ascending: false).range(from, to),
      message: 'O feed demorou demais para responder. Tente novamente.',
    );
    return data.map((row) => CarPost.fromMap(row, viewerId: viewerId)).toList();
  }

  Future<List<CarPost>> explore({
    String? query,
    String? category,
    String? rarity,
  }) async {
    final viewerId = _client.auth.currentUser?.id;
    var request =
        _client.from('posts').select(_postSelect).eq('status', 'active');
    if (category != null && category.isNotEmpty) {
      request = request.eq('category', category);
    }
    if (rarity != null && rarity.isNotEmpty) {
      request = request.eq('rarity', rarity);
    }
    if (query != null && query.trim().isNotEmpty) {
      final text = query.trim();
      request = request.or('make.ilike.%$text%,model.ilike.%$text%');
    }
    final data = await NetworkTimeout.run(
      request.order('created_at', ascending: false).limit(40),
      message: 'A busca demorou demais para responder. Tente novamente.',
    );
    return data.map((row) => CarPost.fromMap(row, viewerId: viewerId)).toList();
  }

  Future<List<CarPost>> monthlyTop({required bool previousMonth}) async {
    final viewerId = _client.auth.currentUser?.id;
    final now = DateTime.now();
    final currentStart = DateTime(now.year, now.month);
    final start = previousMonth
        ? DateTime(currentStart.year, currentStart.month - 1)
        : currentStart;
    final end =
        previousMonth ? currentStart : DateTime(now.year, now.month + 1);
    final data = await NetworkTimeout.run(
      _client
          .from('posts')
          .select(_postSelect)
          .eq('status', 'active')
          .gte('created_at', start.toUtc().toIso8601String())
          .lt('created_at', end.toUtc().toIso8601String())
          .order('likes_count', ascending: false)
          .order('created_at', ascending: false)
          .limit(30),
      message: 'Os destaques do mês demoraram demais para responder.',
    );
    return data.map((row) => CarPost.fromMap(row, viewerId: viewerId)).toList();
  }

  Future<List<CarPost>> byUser(String userId) async {
    final viewerId = _client.auth.currentUser?.id;
    final data = await NetworkTimeout.run(
      _client
          .from('posts')
          .select(_postSelect)
          .eq('status', 'active')
          .eq('user_id', userId)
          .order('created_at', ascending: false),
      message:
          'As publicações do perfil demoraram demais para responder. Tente novamente.',
    );
    return data.map((row) => CarPost.fromMap(row, viewerId: viewerId)).toList();
  }

  Future<List<CarPost>> savedBy(String userId) async {
    final viewerId = _client.auth.currentUser?.id;
    final data = await NetworkTimeout.run(
      _client
          .from('saved_posts')
          .select(_savedPostSelect)
          .eq('user_id', userId)
          .order('created_at', ascending: false),
      message: 'Seus salvos demoraram demais para responder. Tente novamente.',
    );
    return data
        .map(
          (row) => CarPost.fromMap(
            (row['posts'] as Map).cast<String, dynamic>(),
            viewerId: viewerId,
          ),
        )
        .toList();
  }

  Future<CarPost> getById(String postId) async {
    final viewerId = _client.auth.currentUser?.id;
    Object? lastError;

    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final data = await NetworkTimeout.run(
          _client
              .from('posts')
              .select(_postSelect)
              .eq('id', postId)
              .eq('status', 'active')
              .maybeSingle(),
          message: 'A publicação demorou demais para abrir. Tente novamente.',
        );
        if (data != null) {
          return CarPost.fromMap(data, viewerId: viewerId);
        }
      } catch (error) {
        lastError = error;
      }
      await Future<void>.delayed(Duration(milliseconds: 350 * (attempt + 1)));
    }

    try {
      final data = await NetworkTimeout.run(
        _client
            .from('posts')
            .select()
            .eq('id', postId)
            .eq('status', 'active')
            .maybeSingle(),
        message: 'A publicação demorou demais para abrir. Tente novamente.',
      );
      if (data != null) {
        return CarPost.fromMap(data, viewerId: viewerId);
      }
    } catch (error) {
      lastError = error;
    }

    throw StateError(
      lastError == null
          ? 'Publicação não encontrada ou ainda não sincronizada.'
          : 'Falha ao carregar publicação: $lastError',
    );
  }

  Future<String> create({
    required String userId,
    required CreatePostInput input,
    required List<PickedUpload> images,
    void Function(double progress)? onProgress,
  }) async {
    final uploadedPaths = <String>[];
    try {
      final post = await NetworkTimeout.run(
        _client.from('posts').insert(input.toMap(userId)).select('id').single(),
        message: 'A criação da publicação demorou demais. Tente novamente.',
      );
      final postId = post['id'] as String;

      for (var i = 0; i < images.length; i++) {
        final image = images[i];
        final validation = UploadValidator.validate(
          fileName: image.fileName,
          bytes: image.bytes.length,
          currentCount: i,
        );
        if (validation != null) throw Exception(validation);
        final ext =
            p.extension(image.fileName).replaceFirst('.', '').toLowerCase();
        final storagePath = '$userId/posts/$postId/${const Uuid().v4()}.$ext';
        final bytes = image.isVideo
            ? image.bytes
            : await FlutterImageCompress.compressWithList(
                image.bytes,
                minWidth: 1600,
                minHeight: 1600,
                quality: 82,
              );
        await NetworkTimeout.run(
          _client.storage.from('post-images').uploadBinary(
                storagePath,
                bytes,
                fileOptions: FileOptions(contentType: _contentType(ext)),
              ),
          message: 'O upload da mídia demorou demais. Tente novamente.',
        );
        uploadedPaths.add(storagePath);
        final url =
            _client.storage.from('post-images').getPublicUrl(storagePath);
        await NetworkTimeout.run(
          _client.from('post_images').insert({
            'post_id': postId,
            'user_id': userId,
            'path': storagePath,
            'url': url,
            'position': i,
            'media_type': image.mediaType,
          }),
          message: 'A mídia subiu, mas o registro demorou demais.',
        );
        onProgress?.call((i + 1) / images.length);
      }
      onProgress?.call(1);
      return postId;
    } catch (_) {
      for (final path in uploadedPaths) {
        await _client.storage.from('post-images').remove([path]);
      }
      rethrow;
    }
  }

  Future<void> deletePost(String postId) async {
    await NetworkTimeout.run(
      _client.rpc('delete_own_post', params: {'post_uuid': postId}),
      message: 'Não foi possível apagar a publicação agora.',
    );
  }

  Future<void> updatePost(String postId, CreatePostInput input) async {
    await _client.from('posts').update({
      'make': input.make.trim(),
      'model': input.model.trim(),
      'year': input.year,
      'category': input.category,
      'rarity': input.rarity,
      'description': input.description?.trim(),
      'city': input.city?.trim(),
      'state': input.state?.trim(),
      'is_for_sale': input.isForSale,
      'is_sold': input.isForSale && input.isSold,
      'sale_phone': input.isForSale ? _digitsOnly(input.salePhone) : null,
    }).eq('id', postId);
  }

  Future<void> markSold(String postId, bool sold) async {
    await NetworkTimeout.run(
      _client.from('posts').update({'is_sold': sold}).eq('id', postId),
      message: 'Não foi possível atualizar o status de venda agora.',
    );
  }

  Future<void> like(String postId, String userId) async {
    await NetworkTimeout.run(
      _client.from('likes').insert({
        'post_id': postId,
        'user_id': userId,
      }),
      message: 'Não foi possível curtir agora.',
    );
  }

  Future<void> unlike(String postId, String userId) async {
    await NetworkTimeout.run(
      _client
          .from('likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', userId),
      message: 'Não foi possível remover a curtida agora.',
    );
  }

  Future<void> save(String postId, String userId) async {
    await NetworkTimeout.run(
      _client.from('saved_posts').insert({
        'post_id': postId,
        'user_id': userId,
      }),
      message: 'Não foi possível salvar agora.',
    );
  }

  Future<void> unsave(String postId, String userId) async {
    await NetworkTimeout.run(
      _client
          .from('saved_posts')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', userId),
      message: 'Não foi possível remover dos salvos agora.',
    );
  }

  Future<List<Comment>> comments(String postId) async {
    final viewerId = _client.auth.currentUser?.id;
    final data = await NetworkTimeout.run(
      _client
          .from('comments')
          .select(
            '*, profile:profiles!comments_user_id_fkey(*), comment_likes(user_id)',
          )
          .eq('post_id', postId)
          .order('is_pinned', ascending: false)
          .order('created_at'),
      message: 'Os comentários demoraram demais para responder.',
    );
    return data.map((row) => Comment.fromMap(row, viewerId: viewerId)).toList();
  }

  Future<void> comment(
    String postId,
    String userId,
    String body, {
    String? parentCommentId,
  }) async {
    await NetworkTimeout.run(
      _client.from('comments').insert({
        'post_id': postId,
        'user_id': userId,
        'body': body.trim(),
        if (parentCommentId != null) 'parent_comment_id': parentCommentId,
      }),
      message: 'Não foi possível comentar agora.',
    );
  }

  Future<void> deleteComment(String id) async {
    await NetworkTimeout.run(
      _client.from('comments').delete().eq('id', id),
      message: 'Não foi possível apagar o comentário agora.',
    );
  }

  Future<void> toggleCommentPinned(String id, bool pinned) async {
    await NetworkTimeout.run(
      _client.rpc(
        'set_comment_pinned',
        params: {'comment_uuid': id, 'pinned': pinned},
      ),
      message: 'Não foi possível fixar o comentário agora.',
    );
  }

  Future<void> likeComment(String commentId, String userId) async {
    await NetworkTimeout.run(
      _client.from('comment_likes').insert({
        'comment_id': commentId,
        'user_id': userId,
      }),
      message: 'Não foi possível curtir o comentário agora.',
    );
  }

  Future<void> unlikeComment(String commentId, String userId) async {
    await NetworkTimeout.run(
      _client
          .from('comment_likes')
          .delete()
          .eq('comment_id', commentId)
          .eq('user_id', userId),
      message: 'Não foi possível remover a curtida do comentário agora.',
    );
  }

  Future<void> report(String postId, String userId, String reason) async {
    await _client.from('reports').insert({
      'post_id': postId,
      'user_id': userId,
      'reason': reason,
    });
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
