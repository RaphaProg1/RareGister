import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../data/auth_providers.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authActionProvider.notifier)
        .run((repo) => repo.updatePassword(_password.text));
    if (!mounted) return;
    final error = ref.read(authActionProvider).error;
    if (error != null) {
      final message = error is AppException
          ? error.message
          : 'Não foi possível redefinir a senha agora.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.passwordUpdated)));
    context.go('/feed');
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authActionProvider).isLoading;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.newPassword),
        actions: const [FeedHomeButton()],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              context.l10n.resetHelp,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              validator: (value) => Validators.password(value, context.l10n),
              obscureText: true,
              decoration: InputDecoration(labelText: context.l10n.newPassword),
            ),
            const SizedBox(height: 20),
            PrimaryActionButton(
              label: context.l10n.savePassword,
              loading: loading,
              onPressed: _submit,
              icon: Icons.lock_reset_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
