import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../data/auth_providers.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authActionProvider.notifier)
        .run((repo) => repo.resetPassword(_email.text));
    if (!mounted) return;
    final error = ref.read(authActionProvider).error;
    if (error != null) {
      final message = error is AppException
          ? error.message
          : 'Não foi possível enviar o e-mail agora.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.l10n.recoverySent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authActionProvider).isLoading;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.recover),
        actions: const [FeedHomeButton()],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              context.l10n.recoverHelp,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              validator: (value) => Validators.email(value, context.l10n),
              decoration: InputDecoration(labelText: context.l10n.email),
            ),
            const SizedBox(height: 20),
            PrimaryActionButton(
              label: context.l10n.sendLink,
              loading: loading,
              onPressed: _submit,
              icon: Icons.mark_email_read_outlined,
            ),
          ],
        ),
      ),
    );
  }
}
