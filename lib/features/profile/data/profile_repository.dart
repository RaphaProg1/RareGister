import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../domain/profile.dart';

class ProfileRepository {
  SupabaseClient get _client => SupabaseService.client;

  Future<Profile> getById(String id) async {
    final data = await NetworkTimeout.run(
      _client.from('profiles').select().eq('id', id).single(),
      message: 'O perfil demorou demais para responder. Tente novamente.',
    );
    return Profile.fromMap(data);
  }

  Future<List<Profile>> searchUsers(String query) async {
    final term = query.trim();
    final response = await NetworkTimeout.run(
      _client
          .from('profiles')
          .select()
          .or('username.ilike.%$term%,display_name.ilike.%$term%')
          .limit(20),
      message: 'A busca de usuários demorou demais. Tente novamente.',
    );
    return response.map(Profile.fromMap).toList();
  }

  Future<void> update(Profile profile) async {
    await NetworkTimeout.run(
      _client
          .from('profiles')
          .update(profile.editableMap())
          .eq('id', profile.id),
      message: 'A atualização do perfil demorou demais. Tente novamente.',
    );
  }

  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final ext = p.extension(fileName).replaceFirst('.', '').toLowerCase();
    final path = '$userId/avatar-${const Uuid().v4()}.$ext';
    await NetworkTimeout.run(
      _client.storage.from('avatars').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: _contentType(ext),
              upsert: false,
            ),
          ),
      message: 'O upload do avatar demorou demais. Tente novamente.',
    );
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  Future<void> removeAvatar(Profile profile) async {
    await update(profile.copyWith(avatarUrl: ''));
  }

  Future<bool> isFollowing(String followerId, String followingId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('follows')
          .select('follower_id')
          .eq('follower_id', followerId)
          .eq('following_id', followingId)
          .maybeSingle(),
      message: 'O status de follow demorou demais. Tente novamente.',
    );
    return data != null;
  }

  Future<void> follow(String followerId, String followingId) async {
    await NetworkTimeout.run(
      _client.from('follows').insert({
        'follower_id': followerId,
        'following_id': followingId,
      }),
      message: 'A ação de seguir demorou demais. Tente novamente.',
    );
  }

  Future<void> unfollow(String followerId, String followingId) async {
    await NetworkTimeout.run(
      _client
          .from('follows')
          .delete()
          .eq('follower_id', followerId)
          .eq('following_id', followingId),
      message: 'A ação de deixar de seguir demorou demais. Tente novamente.',
    );
  }

  String _contentType(String ext) =>
      ext == 'jpg' || ext == 'jpeg' ? 'image/jpeg' : 'image/$ext';

  Future<List<Profile>> followers(String userId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('follows')
          .select('profiles!follows_follower_id_fkey(*)')
          .eq('following_id', userId),
      message: 'A lista de seguidores demorou demais. Tente novamente.',
    );
    return data
        .map(
          (row) =>
              Profile.fromMap((row['profiles'] as Map).cast<String, dynamic>()),
        )
        .toList();
  }

  Future<List<Profile>> following(String userId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('follows')
          .select('profiles!follows_following_id_fkey(*)')
          .eq('follower_id', userId),
      message: 'A lista de seguindo demorou demais. Tente novamente.',
    );
    return data
        .map(
          (row) =>
              Profile.fromMap((row['profiles'] as Map).cast<String, dynamic>()),
        )
        .toList();
  }

  Future<List<AchievementAward>> achievements(String userId) async {
    final data = await NetworkTimeout.run(
      _client
          .from('achievement_awards')
          .select()
          .eq('user_id', userId)
          .order('period_start', ascending: false)
          .order('rank')
          .limit(60),
      message: 'Os selos demoraram demais para responder. Tente novamente.',
    );
    return data.map(AchievementAward.fromMap).toList();
  }
}
