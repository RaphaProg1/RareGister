import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../../../core/utils/upload_validator.dart';
import '../domain/story.dart';

class StoryRepository {
  static const _select = '*, profile:profiles!stories_user_id_fkey(*)';

  SupabaseClient get _client => SupabaseService.client;

  Future<List<Story>> activeStories() async {
    final data = await NetworkTimeout.run(
      _client
          .from('stories')
          .select(_select)
          .gt('expires_at', DateTime.now().toUtc().toIso8601String())
          .order('created_at', ascending: false)
          .limit(40),
      message: 'Os stories demoraram demais para responder.',
    );
    return data.map(Story.fromMap).toList();
  }

  Future<Story> getById(String id) async {
    final data = await NetworkTimeout.run(
      _client.from('stories').select(_select).eq('id', id).single(),
      message: 'O story demorou demais para abrir.',
    );
    return Story.fromMap(data);
  }

  Future<String> create({
    required String userId,
    required String fileName,
    required Uint8List bytes,
    String? caption,
  }) async {
    final validation = UploadValidator.validate(
      fileName: fileName,
      bytes: bytes.length,
      currentCount: 0,
    );
    if (validation != null) throw Exception(validation);

    final ext = p.extension(fileName).replaceFirst('.', '').toLowerCase();
    final mediaType = UploadValidator.isVideo(fileName) ? 'video' : 'image';
    final uploadBytes = mediaType == 'video'
        ? bytes
        : await FlutterImageCompress.compressWithList(
            bytes,
            minWidth: 1600,
            minHeight: 1600,
            quality: 84,
          );
    final path = '$userId/stories/${const Uuid().v4()}.$ext';
    await NetworkTimeout.run(
      _client.storage.from('stories').uploadBinary(
            path,
            uploadBytes,
            fileOptions: FileOptions(contentType: _contentType(ext)),
          ),
      message: 'O upload do story demorou demais.',
    );

    final url = _client.storage.from('stories').getPublicUrl(path);
    try {
      final story = await NetworkTimeout.run(
        _client
            .from('stories')
            .insert({
              'user_id': userId,
              'image_url': url,
              'image_path': path,
              'media_type': mediaType,
              'caption':
                  caption?.trim().isEmpty == true ? null : caption?.trim(),
            })
            .select('id')
            .single(),
        message: 'O story subiu, mas o registro demorou demais.',
      );
      return story['id'] as String;
    } catch (_) {
      await _client.storage.from('stories').remove([path]);
      rethrow;
    }
  }

  Future<void> delete(String storyId) async {
    final story = await getById(storyId);
    await NetworkTimeout.run(
      _client.from('stories').delete().eq('id', storyId),
      message: 'Não foi possível apagar o story agora.',
    );
    await _client.storage.from('stories').remove([story.imagePath]);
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
