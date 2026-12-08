import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../domain/post.dart';
import 'post_repository.dart';

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => PostRepository(),
);

final feedProvider = AsyncNotifierProvider<FeedController, List<CarPost>>(
  FeedController.new,
);

class FeedController extends AsyncNotifier<List<CarPost>> {
  int _page = 0;
  String? _highlight;
  bool _loadingMore = false;

  @override
  Future<List<CarPost>> build() async {
    return _load(reset: true);
  }

  Future<List<CarPost>> _load({required bool reset}) async {
    if (reset) _page = 0;
    final posts = await ref
        .read(postRepositoryProvider)
        .feed(page: _page, highlight: _highlight);
    return reset ? posts : [...state.valueOrNull ?? [], ...posts];
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(reset: true));
  }

  Future<void> loadMore() async {
    if (_loadingMore) return;
    _loadingMore = true;
    _page++;
    final previous = state.valueOrNull ?? [];
    state = await AsyncValue.guard(() => _load(reset: false));
    if (state.hasError) _page--;
    if (state.valueOrNull?.isEmpty ?? false) state = AsyncData(previous);
    _loadingMore = false;
  }

  Future<void> setHighlight(String? highlight) async {
    _highlight = highlight;
    await refresh();
  }
}

final postByIdProvider = FutureProvider.family<CarPost, String>((ref, id) {
  return ref.watch(postRepositoryProvider).getById(id);
});

final commentsProvider = FutureProvider.family<List<Comment>, String>((
  ref,
  postId,
) {
  return ref.watch(postRepositoryProvider).comments(postId);
});

final postsByUserProvider = FutureProvider.family<List<CarPost>, String>((
  ref,
  userId,
) {
  return ref.watch(postRepositoryProvider).byUser(userId);
});

final savedPostsProvider = FutureProvider<List<CarPost>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Future.value([]);
  return ref.watch(postRepositoryProvider).savedBy(user.id);
});

final monthlyTopPostsProvider =
    FutureProvider.family<List<CarPost>, bool>((ref, previousMonth) {
  return ref
      .watch(postRepositoryProvider)
      .monthlyTop(previousMonth: previousMonth);
});

class PostActionController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Object?> toggleLike(CarPost post) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return 'Entre novamente para curtir.';
    final repo = ref.read(postRepositoryProvider);
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => post.isLiked
          ? repo.unlike(post.id, user.id)
          : repo.like(post.id, user.id),
    );
    state = nextState;
    if (nextState.hasError) return nextState.error;
    ref.invalidate(feedProvider);
    ref.invalidate(postByIdProvider(post.id));
    return null;
  }

  Future<Object?> toggleSave(CarPost post) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return 'Entre novamente para salvar.';
    final repo = ref.read(postRepositoryProvider);
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => post.isSaved
          ? repo.unsave(post.id, user.id)
          : repo.save(post.id, user.id),
    );
    state = nextState;
    if (nextState.hasError) return nextState.error;
    ref.invalidate(feedProvider);
    ref.invalidate(postByIdProvider(post.id));
    return null;
  }

  Future<Object?> addComment(
    String postId,
    String body, {
    String? parentCommentId,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return 'Entre novamente para comentar.';
    if (body.trim().isEmpty) return 'Escreva um comentário antes de enviar.';
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref.read(postRepositoryProvider).comment(
            postId,
            user.id,
            body,
            parentCommentId: parentCommentId,
          ),
    );
    state = nextState;
    if (nextState.hasError) return nextState.error;
    ref.invalidate(commentsProvider(postId));
    ref.invalidate(postByIdProvider(postId));
    return null;
  }

  Future<Object?> toggleCommentLike(Comment comment) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return 'Entre novamente para curtir.';
    final repo = ref.read(postRepositoryProvider);
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => comment.isLiked
          ? repo.unlikeComment(comment.id, user.id)
          : repo.likeComment(comment.id, user.id),
    );
    state = nextState;
    if (nextState.hasError) return nextState.error;
    ref.invalidate(commentsProvider(comment.postId));
    return null;
  }

  Future<Object?> toggleCommentPinned(Comment comment) async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref
          .read(postRepositoryProvider)
          .toggleCommentPinned(comment.id, !comment.isPinned),
    );
    state = nextState;
    if (nextState.hasError) return nextState.error;
    ref.invalidate(commentsProvider(comment.postId));
    return null;
  }
}

final postActionProvider = AsyncNotifierProvider<PostActionController, void>(
  PostActionController.new,
);
