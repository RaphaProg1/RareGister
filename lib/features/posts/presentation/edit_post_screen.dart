import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../data/post_providers.dart';
import '../data/post_repository.dart';
import '../domain/post.dart';

class EditPostScreen extends ConsumerStatefulWidget {
  const EditPostScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends ConsumerState<EditPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _description = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _salePhone = TextEditingController();
  String _category = AppConstants.carCategories.first;
  String _rarity = AppConstants.rarities[2];
  bool _isForSale = false;
  bool _isSold = false;
  bool _acceptedSaleTerms = false;
  bool _filled = false;
  bool _saving = false;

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

  void _fill(CarPost post) {
    if (_filled) return;
    _make.text = post.make;
    _model.text = post.model;
    _year.text = post.year?.toString() ?? '';
    _description.text = post.description ?? '';
    _city.text = post.city ?? '';
    _state.text = post.state ?? '';
    _salePhone.text = post.salePhone ?? '';
    _category = post.category;
    _rarity = post.rarity;
    _isForSale = post.isForSale;
    _isSold = post.isSold;
    _acceptedSaleTerms = post.isForSale;
    _filled = true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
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
    setState(() => _saving = true);
    await ref.read(postRepositoryProvider).updatePost(
          widget.id,
          CreatePostInput(
            make: _make.text,
            model: _model.text,
            year: int.tryParse(_year.text.trim()),
            category: _category,
            rarity: _rarity,
            description: _description.text,
            city: _city.text,
            state: _state.text,
            isForSale: _isForSale,
            isSold: _isSold,
            salePhone: _salePhone.text,
          ),
        );
    ref.invalidate(postByIdProvider(widget.id));
    ref.invalidate(feedProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final postValue = ref.watch(postByIdProvider(widget.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar publicação'),
        actions: const [FeedHomeButton()],
      ),
      body: postValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) =>
            const Center(child: Text('Não foi possível abrir a publicação.')),
        data: (post) {
          _fill(post);
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _make,
                  validator: (v) => Validators.requiredText(v, 'marca'),
                  decoration: InputDecoration(labelText: context.l10n.make),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _model,
                  validator: (v) => Validators.requiredText(v, 'modelo'),
                  decoration: InputDecoration(labelText: context.l10n.model),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _year,
                  validator: Validators.year,
                  keyboardType: TextInputType.number,
                  decoration:
                      InputDecoration(labelText: context.l10n.optionalYear),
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
                  onChanged: (value) =>
                      setState(() => _category = value ?? _category),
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
                  onChanged: (value) =>
                      setState(() => _rarity = value ?? _rarity),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  validator: (v) =>
                      Validators.optionalText(v, 'descrição', max: 500),
                  minLines: 3,
                  maxLines: 5,
                  decoration:
                      InputDecoration(labelText: context.l10n.description),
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
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _isForSale,
                  onChanged: _saving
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
                    onChanged: _saving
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
                    onChanged: _saving
                        ? null
                        : (value) => setState(
                              () => _acceptedSaleTerms = value ?? false,
                            ),
                    title: const Text('Li e aceito os termos de venda'),
                    subtitle: const Text(
                      'O RareGister não se responsabiliza por danos financeiros, negociações, pagamentos, documentos ou entrega do veículo.',
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
                const SizedBox(height: 20),
                PrimaryActionButton(
                  label: context.l10n.saveChanges,
                  loading: _saving,
                  onPressed: _save,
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
