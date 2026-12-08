import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/story.dart';
import 'story_repository.dart';

final storyRepositoryProvider = Provider<StoryRepository>(
  (ref) => StoryRepository(),
);

final activeStoriesProvider = FutureProvider<List<Story>>((ref) {
  return ref.watch(storyRepositoryProvider).activeStories();
});

final storyByIdProvider = FutureProvider.family<Story, String>((ref, id) {
  return ref.watch(storyRepositoryProvider).getById(id);
});
