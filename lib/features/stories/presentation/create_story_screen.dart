import 'package:raregister/l10n/languages.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/error_messages.dart';
import '../../../core/utils/upload_validator.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../../auth/data/auth_providers.dart';
import '../data/story_providers.dart';

class CreateStoryScreen extends ConsumerStatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  ConsumerState<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends ConsumerState<CreateStoryScreen> {
  final _caption = TextEditingController();
  XFile? _media;
  bool _posting = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 96,
    );
    if (file != null) setState(() => _media = file);
  }

  Future<void> _pickVideo() async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file != null) setState(() => _media = file);
  }

  Future<void> _post() async {
    final media = _media;
    final user = ref.read(currentUserProvider);
    if (media == null || user == null || _posting) return;
    setState(() => _posting = true);
    try {
      final id = await ref.read(storyRepositoryProvider).create(
            userId: user.id,
            fileName: media.name,
            bytes: await media.readAsBytes(),
            caption: _caption.text,
          );
      ref.invalidate(activeStoriesProvider);
      if (!mounted) return;
      context.go('/stories/$id');
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyError(error))));
      }
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = _media;
    final isVideo = media != null && UploadValidator.isVideo(media.name);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo momento'),
        actions: const [FeedHomeButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 9 / 14,
            child: InkWell(
              onTap: _posting ? null : _pickImage,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: media == null
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined, size: 42),
                            SizedBox(height: 8),
                            Text('Selecionar foto ou vídeo'),
                          ],
                        ),
                      )
                    : isVideo
                        ? const Center(
                            child: Icon(
                              Icons.play_circle_outline_rounded,
                              size: 56,
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child:
                                Image.file(File(media.path), fit: BoxFit.cover),
                          ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Momentos ficam ativos por 24 horas e depois somem do feed.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _posting ? null : _pickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(context.l10n.photo),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _posting ? null : _pickVideo,
                  icon: const Icon(Icons.video_library_outlined),
                  label: Text(context.l10n.video),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _caption,
            maxLength: 180,
            decoration: const InputDecoration(labelText: 'Legenda opcional'),
          ),
          const SizedBox(height: 8),
          PrimaryActionButton(
            label: 'Publicar momento',
            loading: _posting,
            onPressed: media == null ? null : _post,
            icon: Icons.bolt_rounded,
          ),
        ],
      ),
    );
  }
}
