import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/upload_validator.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../../auth/data/auth_providers.dart';
import '../data/profile_providers.dart';
import '../domain/profile.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _bio = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  bool _saving = false;
  String? _avatarUrl;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    _city.dispose();
    _state.dispose();
    super.dispose();
  }

  void _fill(Profile profile) {
    if (_name.text.isNotEmpty) return;
    _name.text = profile.displayName;
    _username.text = profile.username;
    _bio.text = profile.bio ?? '';
    _city.text = profile.city ?? '';
    _state.text = profile.state ?? '';
    _avatarUrl = profile.avatarUrl;
  }

  Future<void> _uploadAvatar(Profile profile) async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final error = UploadValidator.validate(
      fileName: file.name,
      bytes: bytes.length,
      currentCount: 0,
    );
    if (error != null) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }
    final url = await ref
        .read(profileRepositoryProvider)
        .uploadAvatar(userId: profile.id, bytes: bytes, fileName: file.name);
    setState(() => _avatarUrl = url);
  }

  Future<void> _save(Profile profile) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final next = profile.copyWith(
      displayName: _name.text.trim(),
      username: _username.text.trim().toLowerCase(),
      bio: _bio.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim().toUpperCase(),
      avatarUrl: _avatarUrl ?? '',
    );
    await ref.read(profileRepositoryProvider).update(next);
    ref.invalidate(myProfileProvider);
    ref.invalidate(profileByIdProvider(profile.id));
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Perfil atualizado.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileValue = user == null
        ? const AsyncValue<Profile?>.data(null)
        : ref.watch(myProfileProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.editProfile),
        actions: const [FeedHomeButton()],
      ),
      body: profileValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) =>
            const Center(child: Text('Não foi possível abrir o perfil.')),
        data: (profile) {
          if (profile == null) return const SizedBox.shrink();
          _fill(profile);
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundImage: _avatarUrl?.isNotEmpty == true
                            ? NetworkImage(_avatarUrl!)
                            : null,
                        child: _avatarUrl?.isNotEmpty == true
                            ? null
                            : const Icon(Icons.person_rounded),
                      ),
                      TextButton.icon(
                        onPressed: () => _uploadAvatar(profile),
                        icon: const Icon(Icons.image_outlined),
                        label: const Text('Enviar avatar'),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() => _avatarUrl = ''),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Remover avatar'),
                      ),
                    ],
                  ),
                ),
                TextFormField(
                  controller: _name,
                  validator: (v) => Validators.requiredText(v, 'nome'),
                  decoration: InputDecoration(labelText: context.l10n.name),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _username,
                  validator: (value) =>
                      Validators.username(value, context.l10n),
                  decoration: InputDecoration(labelText: context.l10n.username),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bio,
                  validator: (v) =>
                      Validators.optionalText(v, 'biografia', max: 180),
                  minLines: 3,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: context.l10n.bio),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _city,
                  validator: (v) => Validators.optionalText(v, 'cidade'),
                  decoration: InputDecoration(labelText: context.l10n.city),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _state,
                  validator: (v) =>
                      Validators.optionalText(v, 'estado', max: 2),
                  decoration: InputDecoration(labelText: context.l10n.state),
                ),
                const SizedBox(height: 20),
                PrimaryActionButton(
                  label: 'Salvar perfil',
                  loading: _saving,
                  onPressed: () => _save(profile),
                  icon: Icons.save_outlined,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
