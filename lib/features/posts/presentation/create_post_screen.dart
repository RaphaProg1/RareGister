import 'package:raregister/l10n/languages.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/utils/city_coordinates.dart';
import '../../../core/utils/safe_location.dart';
import '../../../core/utils/upload_validator.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../../auth/data/auth_providers.dart';
import '../data/post_providers.dart';
import '../data/post_repository.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _description = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _salePhone = TextEditingController();
  final _media = <XFile>[];
  DateTime _sightedAt = DateTime.now();
  String _category = AppConstants.carCategories.first;
  String _rarity = AppConstants.rarities[2];
  bool _useLocation = false;
  bool _isForSale = false;
  bool _isSold = false;
  bool _acceptedSaleTerms = false;
  bool _submitting = false;
  double _progress = 0;
  ApproximateLocation? _location;
  String? _locationMessage;

  @override
  void dispose() {
    _make.dispose();
    _model.dispose();
    _year.dispose();
    _description.dispose();
    _city.dispose();
    _state.dispose();
    _salePhone.dispose();
    super.dispose();
  }

  Future<void> _pickGallery() async {
    final files = await _picker.pickMultiImage(imageQuality: 96);
    await _addMedia(files);
  }

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file != null) await _addMedia([file]);
  }

  Future<void> _pickCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 96,
    );
    if (file != null) await _addMedia([file]);
  }

  Future<void> _addMedia(List<XFile> files) async {
    for (final file in files) {
      final bytes = await file.length();
      final error = UploadValidator.validate(
        fileName: file.name,
        bytes: bytes,
        currentCount: _media.length,
      );
      if (error != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
        continue;
      }
      setState(() => _media.add(file));
    }
  }

  Future<void> _pickSightingDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sightedAt,
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        _sightedAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _sightedAt.hour,
          _sightedAt.minute,
        );
      });
    }
  }

  Future<void> _resolveLocation(bool enabled) async {
    if (enabled && !ref.read(appPreferencesProvider).locationPrivacyEnabled) {
      setState(() {
        _useLocation = false;
        _location = null;
        _locationMessage =
            'Localização desativada nas configurações. Use Cidade e UF.';
      });
      return;
    }
    setState(() {
      _useLocation = enabled;
      _locationMessage = null;
      if (!enabled) _location = null;
    });
    if (!enabled) return;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        _useLocation = false;
        _locationMessage =
            'Permissão negada. Você ainda pode publicar sem localização.';
      });
      return;
    }
    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _location = SafeLocation.approximate(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      _locationMessage =
          'Localização aproximada ativada. Coordenadas exatas nunca são salvas.';
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_media.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione pelo menos uma foto ou vídeo.')),
      );
      return;
    }
    if (_isForSale && !_acceptedSaleTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Para anunciar venda, confirme que leu e aceita os termos.',
          ),
        ),
      );
      return;
    }
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _submitting = true);
    try {
      final uploads = <PickedUpload>[];
      for (final image in _media) {
        uploads.add(
          PickedUpload(
            fileName: image.name,
            bytes: await image.readAsBytes(),
            mediaType: UploadValidator.isVideo(image.name) ? 'video' : 'image',
          ),
        );
      }
      final cityLocation = _location ??
          CityCoordinates.approximateFor(
            city: _city.text,
            state: _state.text,
          );
      final postId = await ref.read(postRepositoryProvider).create(
            userId: user.id,
            input: CreatePostInput(
              make: _make.text,
              model: _model.text,
              year: int.tryParse(_year.text.trim()),
              category: _category,
              rarity: _rarity,
              description: _description.text,
              city: _city.text,
              state: _state.text,
              latitude: cityLocation?.latitude,
              longitude: cityLocation?.longitude,
              sightedAt: _sightedAt,
              isForSale: _isForSale,
              isSold: _isSold,
              salePhone: _salePhone.text,
            ),
            images: uploads,
            onProgress: (value) => setState(() => _progress = value),
          );
      ref.invalidate(feedProvider);
      ref.invalidate(postByIdProvider(postId));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Publicação criada com sucesso.')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      context.go('/posts/$postId');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Falha ao publicar: $error')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationPrivacyEnabled =
        ref.watch(appPreferencesProvider).locationPrivacyEnabled;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.publish),
        actions: const [FeedHomeButton()],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _submitting ? null : _pickGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14), backgroundColor: Theme.of(context).colorScheme.surface),
                    label: Text(context.l10n.photos, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _submitting ? null : _pickVideo,
                    icon: const Icon(Icons.video_library_outlined),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14), backgroundColor: Theme.of(context).colorScheme.surface),
                    label: Text(context.l10n.video, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _submitting ? null : _pickCamera,
                    icon: const Icon(Icons.camera_alt_outlined),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14), backgroundColor: Theme.of(context).colorScheme.surface),
                    label: Text(context.l10n.camera, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_media.isNotEmpty)
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _media.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: UploadValidator.isVideo(_media[index].name)
                            ? Container(
                                width: 112,
                                height: 112,
                                color: Theme.of(context).colorScheme.surface,
                                child: const Icon(
                                  Icons.play_circle_outline_rounded,
                                  size: 42,
                                ),
                              )
                            : Image.file(
                                File(_media[index].path),
                                width: 112,
                                height: 112,
                                fit: BoxFit.cover,
                              ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton.filledTonal(
                          tooltip: 'Remover imagem',
                          onPressed: _submitting
                              ? null
                              : () => setState(() => _media.removeAt(index)),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _make,
              validator: (v) => Validators.requiredText(v, 'marca', max: 40),
              decoration: InputDecoration(labelText: context.l10n.make),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _model,
              validator: (v) => Validators.requiredText(v, 'modelo', max: 50),
              decoration: InputDecoration(labelText: context.l10n.model),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _year,
              validator: Validators.year,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: context.l10n.optionalYear),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(labelText: context.l10n.category),
              items: AppConstants.carCategories
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(context.carLabel(value)),
                    ),
                  )
                  .toList(),
              onChanged: _submitting
                  ? null
                  : (value) => setState(() => _category = value ?? _category),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _rarity,
              decoration: InputDecoration(labelText: context.l10n.rarity),
              items: AppConstants.rarities
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(context.carLabel(value)),
                    ),
                  )
                  .toList(),
              onChanged: _submitting
                  ? null
                  : (value) => setState(() => _rarity = value ?? _rarity),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              validator: (v) =>
                  Validators.optionalText(v, 'descrição', max: 500),
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(labelText: context.l10n.description),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(context.l10n.sightingDate),
              subtitle: Text(
                  DateFormat.yMd(Localizations.localeOf(context).toString())
                      .format(_sightedAt)),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: _submitting ? null : _pickSightingDate,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _city,
                    validator: (v) =>
                        Validators.optionalText(v, 'cidade', max: 60),
                    decoration: InputDecoration(
                      labelText: context.l10n.optionalCity,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 96,
                  child: TextFormField(
                    controller: _state,
                    validator: (v) =>
                        Validators.optionalText(v, 'estado', max: 2),
                    decoration: const InputDecoration(labelText: 'UF'),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              value: locationPrivacyEnabled && _useLocation,
              onChanged: _submitting || !locationPrivacyEnabled
                  ? null
                  : _resolveLocation,
              title: const Text('Usar localização atual aproximada'),
              subtitle: Text(
                !locationPrivacyEnabled
                    ? 'Localização atual desativada nas configurações.'
                    : _locationMessage ??
                        'Ative apenas se você está no local do avistamento agora. Para outra cidade, preencha Cidade e UF.',
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: _isForSale,
              onChanged: _submitting
                  ? null
                  : (value) => setState(() {
                        _isForSale = value;
                        if (!value) {
                          _isSold = false;
                          _acceptedSaleTerms = false;
                          _salePhone.clear();
                        }
                      }),
              title: const Text('Anunciar este carro para venda'),
              subtitle: const Text(
                'Mostra um botão para interessados chamarem no WhatsApp.',
              ),
            ),
            if (_isForSale) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _salePhone,
                validator: (value) {
                  final error = Validators.phone(value);
                  if (error != null) return error;
                  final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
                  if (digits.isEmpty) return 'Informe telefone com DDD.';
                  return null;
                },
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Telefone com DDD',
                  helperText: 'Exemplo: 11999998888',
                ),
              ),
              SwitchListTile(
                value: _isSold,
                onChanged: _submitting
                    ? null
                    : (value) => setState(() => _isSold = value),
                title: const Text('Já foi vendido'),
                subtitle: const Text(
                  'O post continua visível, mas aparece como vendido.',
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _acceptedSaleTerms,
                onChanged: _submitting
                    ? null
                    : (value) =>
                        setState(() => _acceptedSaleTerms = value ?? false),
                title: const Text('Li e aceito os termos de venda'),
                subtitle: const Text(
                  'O RareGister não se responsabiliza por danos financeiros, negociações, pagamentos, documentos ou entrega do veículo.',
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
            if (_submitting) ...[
              LinearProgressIndicator(value: _progress == 0 ? null : _progress),
              const SizedBox(height: 12),
            ],
            PrimaryActionButton(
              label: 'Publicar avistamento',
              loading: _submitting,
              onPressed: _submit,
              icon: Icons.publish_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
