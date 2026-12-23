import 'package:raregister/l10n/languages.dart';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/upload_validator.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/data/auth_providers.dart';
import '../data/boost_providers.dart';
import '../data/boost_repository.dart';
import '../domain/boost_request.dart';

class BoostsScreen extends ConsumerStatefulWidget {
  const BoostsScreen({super.key});

  @override
  ConsumerState<BoostsScreen> createState() => _BoostsScreenState();
}

class _BoostsScreenState extends ConsumerState<BoostsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _businessName = TextEditingController();
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _targetUrl = TextEditingController();
  final _ctaLabel = TextEditingController(text: 'Saiba mais');

  String _category = 'Concessionária';
  String _mediaType = 'image';
  String? _selectedMediaName;
  Uint8List? _selectedMediaBytes;
  String? _editingId;
  String? _editingMediaUrl;
  BoostPlan _plan = AppConstants.boostPlans.first;
  bool _saving = false;
  String? _busyAdId;

  static const _categories = [
    'Consórcio',
    'Concessionária',
    'Autopeças',
    'Mecânica',
    'Estética automotiva',
    'Evento',
    'Outro',
  ];

  bool get _isEditing => _editingId != null;

  @override
  void dispose() {
    _businessName.dispose();
    _title.dispose();
    _body.dispose();
    _targetUrl.dispose();
    _ctaLabel.dispose();
    super.dispose();
  }

  Future<void> _pickAdImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 96,
    );
    if (file != null) await _setAdMedia(file, forcedMediaType: 'image');
  }

  Future<void> _pickAdVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file != null) await _setAdMedia(file, forcedMediaType: 'video');
  }

  Future<void> _setAdMedia(
    XFile file, {
    required String forcedMediaType,
  }) async {
    final length = await file.length();
    final error = UploadValidator.validate(
      fileName: file.name,
      bytes: length,
      currentCount: 0,
    );
    if (error != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    final isVideo = UploadValidator.isVideo(file.name);
    if (forcedMediaType == 'image' && isVideo) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escolha um arquivo de imagem.')),
      );
      return;
    }
    if (forcedMediaType == 'video' && !isVideo) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escolha um arquivo de vídeo.')),
      );
      return;
    }

    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _selectedMediaName = file.name;
      _selectedMediaBytes = bytes;
      _editingMediaUrl = null;
      _mediaType = forcedMediaType;
    });
  }

  void _clearAdMedia() {
    setState(() {
      _selectedMediaName = null;
      _selectedMediaBytes = null;
      _editingMediaUrl = null;
      _mediaType = 'image';
    });
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _businessName.clear();
    _title.clear();
    _body.clear();
    _targetUrl.clear();
    _ctaLabel.text = 'Saiba mais';
    setState(() {
      _category = 'Concessionária';
      _mediaType = 'image';
      _selectedMediaName = null;
      _selectedMediaBytes = null;
      _editingId = null;
      _editingMediaUrl = null;
      _plan = AppConstants.boostPlans.first;
    });
  }

  void _startEdit(BoostRequest ad) {
    final matchingPlan = AppConstants.boostPlans.where(
      (plan) => plan.amount == ad.planAmount,
    );
    _businessName.text = ad.businessName;
    _title.text = ad.title;
    _body.text = ad.body;
    _targetUrl.text = ad.targetUrl;
    _ctaLabel.text = ad.ctaLabel;
    setState(() {
      _editingId = ad.id;
      _editingMediaUrl = ad.mediaUrl;
      _selectedMediaName = null;
      _selectedMediaBytes = null;
      _category = _categories.contains(ad.category) ? ad.category : 'Outro';
      _mediaType = ad.mediaType;
      _plan = matchingPlan.isEmpty
          ? AppConstants.boostPlans.first
          : matchingPlan.first;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Editando anúncio. Salve as alterações.')),
    );
  }

  Widget _buildAdMediaPicker() {
    final selectedBytes = _selectedMediaBytes;
    final selectedName = _selectedMediaName;
    final hasSelectedMedia = selectedBytes != null && selectedName != null;
    final existingMediaUrl = _editingMediaUrl?.trim() ?? '';
    final hasExistingMedia = existingMediaUrl.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 360;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: compact
                      ? constraints.maxWidth
                      : (constraints.maxWidth - 10) / 2,
                  child: OutlinedButton.icon(
                    onPressed: _saving ? null : _pickAdImage,
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Inserir imagem'),
                  ),
                ),
                SizedBox(
                  width: compact
                      ? constraints.maxWidth
                      : (constraints.maxWidth - 10) / 2,
                  child: OutlinedButton.icon(
                    onPressed: _saving ? null : _pickAdVideo,
                    icon: const Icon(Icons.video_library_outlined),
                    label: const Text('Inserir vídeo'),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          hasSelectedMedia || hasExistingMedia
              ? 'Mídia do anúncio'
              : 'Opcional: envie uma imagem ou vídeo do anúncio.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (hasSelectedMedia || hasExistingMedia) ...[
          const SizedBox(height: 10),
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: hasSelectedMedia
                    ? _SelectedMediaPreview(
                        bytes: selectedBytes,
                        fileName: selectedName,
                        mediaType: _mediaType,
                      )
                    : _ExistingMediaPreview(
                        url: existingMediaUrl,
                        mediaType: _mediaType,
                      ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filledTonal(
                  tooltip: 'Remover arquivo',
                  onPressed: _saving ? null : _clearAdMedia,
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final wasEditing = _isEditing;
    setState(() => _saving = true);
    try {
      final input = CreateBoostInput(
        businessName: _businessName.text,
        category: _category,
        title: _title.text,
        body: _body.text,
        mediaUrl: _editingMediaUrl,
        mediaType: _mediaType,
        targetUrl: _targetUrl.text,
        ctaLabel: _ctaLabel.text,
        planAmount: _plan.amount,
        visibilityWeight: _plan.visibilityWeight,
      );
      final pickedMedia = _selectedMediaBytes == null
          ? null
          : PickedBoostMedia(
              fileName: _selectedMediaName!,
              bytes: _selectedMediaBytes!,
            );

      if (_isEditing) {
        await ref.read(boostRepositoryProvider).update(
              user.id,
              _editingId!,
              input,
              media: pickedMedia,
            );
      } else {
        await ref.read(boostRepositoryProvider).create(
              user.id,
              input,
              media: pickedMedia,
            );
      }

      _resetForm();
      ref.invalidate(myBoostRequestsProvider);
      ref.invalidate(activeBoostsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasEditing
                ? 'Anúncio atualizado.'
                : 'Anúncio gratuito ativado por 30 dias.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha ao salvar anúncio: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteAd(BoostRequest ad) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover anúncio?'),
        content: Text(
          'O anúncio "${ad.title}" vai sair do feed e da sua lista.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;
    setState(() => _busyAdId = ad.id);
    try {
      await ref.read(boostRepositoryProvider).delete(user.id, ad.id);
      if (_editingId == ad.id) _resetForm();
      ref.invalidate(myBoostRequestsProvider);
      ref.invalidate(activeBoostsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anúncio removido.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha ao remover anúncio: $error')),
      );
    } finally {
      if (mounted) setState(() => _busyAdId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(myBoostRequestsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.ads),
        actions: const [FeedHomeButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myBoostRequestsProvider);
          ref.invalidate(activeBoostsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Text(
              _isEditing ? 'Editar anúncio' : 'Criar anúncio',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Anúncios gratuitos ficam ativos por 30 dias e aparecem no feed.',
            ),
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _businessName,
                        validator: (value) => Validators.requiredText(
                          value,
                          'nome do anunciante',
                          max: 80,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Nome da empresa ou anunciante',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: InputDecoration(
                          labelText: context.l10n.category,
                        ),
                        items: _categories
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                        onChanged: _saving
                            ? null
                            : (value) =>
                                setState(() => _category = value ?? _category),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _title,
                        maxLength: 90,
                        validator: (value) => Validators.requiredText(
                          value,
                          'título do anúncio',
                          max: 90,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Título do anúncio',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _body,
                        maxLength: 220,
                        minLines: 2,
                        maxLines: 4,
                        validator: (value) => Validators.optionalText(
                          value,
                          'descrição do anúncio',
                          max: 220,
                        ),
                        decoration: InputDecoration(
                          labelText: context.l10n.description,
                          hintText:
                              'Ex.: peças premium, consórcio, evento ou oferta.',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAdMediaPicker(),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _targetUrl,
                        keyboardType: TextInputType.url,
                        validator: Validators.requiredUrl,
                        decoration: const InputDecoration(
                          labelText: 'Link do botão Saiba mais',
                          hintText: 'https://seusite.com/promocao',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _ctaLabel,
                        maxLength: 24,
                        validator: (value) => Validators.requiredText(
                          value,
                          'texto do botão',
                          max: 24,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Texto do botão',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<BoostPlan>(
                        initialValue: _plan,
                        decoration: const InputDecoration(labelText: 'Plano'),
                        items: AppConstants.boostPlans
                            .map(
                              (plan) => DropdownMenuItem(
                                value: plan,
                                child: Text(
                                  '${plan.displayLabel} • ativo por 30 dias',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _saving
                            ? null
                            : (value) => setState(() => _plan = value ?? _plan),
                      ),
                      const SizedBox(height: 16),
                      PrimaryActionButton(
                        label: _isEditing
                            ? 'Salvar alterações'
                            : 'Publicar anúncio',
                        icon: _isEditing
                            ? Icons.save_outlined
                            : Icons.campaign_outlined,
                        loading: _saving,
                        onPressed: _saving ? null : _submit,
                      ),
                      if (_isEditing) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _saving ? null : _resetForm,
                          icon: const Icon(Icons.close),
                          label: const Text('Cancelar edição'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Meus anúncios',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            requests.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => ErrorState(
                message: 'Não foi possível carregar seus anúncios.',
                onRetry: () => ref.invalidate(myBoostRequestsProvider),
              ),
              data: (items) => items.isEmpty
                  ? const EmptyState(
                      title: 'Nenhum anúncio',
                      message: 'Seus anúncios aparecem aqui.',
                    )
                  : Column(
                      children: items
                          .map(
                            (item) => _MyBoostCard(
                              ad: item,
                              busy: _busyAdId == item.id,
                              onEdit: _saving ? null : () => _startEdit(item),
                              onDelete: _saving ? null : () => _deleteAd(item),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedMediaPreview extends StatelessWidget {
  const _SelectedMediaPreview({
    required this.bytes,
    required this.fileName,
    required this.mediaType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mediaType;

  @override
  Widget build(BuildContext context) {
    if (mediaType == 'video') {
      return _VideoPlaceholder(label: fileName);
    }
    return Image.memory(
      bytes,
      height: 150,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }
}

class _ExistingMediaPreview extends StatelessWidget {
  const _ExistingMediaPreview({required this.url, required this.mediaType});

  final String url;
  final String mediaType;

  @override
  Widget build(BuildContext context) {
    if (mediaType == 'video') {
      return _VideoPlaceholder(label: 'Vídeo atual');
    }
    return CachedNetworkImage(
      imageUrl: url,
      height: 150,
      width: double.infinity,
      fit: BoxFit.cover,
      errorWidget: (_, __, ___) => const _VideoPlaceholder(
        label: 'Não foi possível carregar a mídia atual',
      ),
    );
  }
}

class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      width: double.infinity,
      color: Theme.of(context).colorScheme.surface,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_circle_outline, size: 44),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _MyBoostCard extends StatelessWidget {
  const _MyBoostCard({
    required this.ad,
    required this.busy,
    required this.onEdit,
    required this.onDelete,
  });

  final BoostRequest ad;
  final bool busy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final expires = DateFormat.yMd(Localizations.localeOf(context).toString())
        .format(ad.expiresAt.toLocal());
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.neon.withValues(alpha: .12),
                  child: const Icon(Icons.campaign_outlined),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ad.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${ad.businessName} • ${ad.category}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(ad.statusLabel)),
                Chip(
                    label: Text(ad.planAmount == 0
                        ? 'Grátis'
                        : 'R\$ ${ad.planAmount}')),
                Chip(label: Text('Até $expires')),
              ],
            ),
            if (ad.body.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                ad.body.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(context.l10n.edit),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : onDelete,
                    icon: busy
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_outline),
                    label: Text(context.l10n.remove),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
