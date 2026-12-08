import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/primary_action_button.dart';
import '../data/auth_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _googleLoading = false;
  bool _appleLoading = false;
  String? _confirmationEmail;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authActionProvider.notifier).run(
          (repo) => repo.signUp(
            displayName: _name.text,
            username: _username.text,
            email: _email.text,
            password: _password.text,
          ),
        );
    final error = ref.read(authActionProvider).error;
    if (!mounted) return;
    if (error == null) {
      setState(() => _confirmationEmail = _email.text.trim());
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text((error as AppException).message)));
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_googleLoading) return;
    setState(() => _googleLoading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conclua o cadastro no navegador.')),
      );
    } on AppException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  Future<void> _signInWithApple() async {
    if (_appleLoading) return;
    setState(() => _appleLoading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithApple();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conclua o cadastro com Apple no navegador.'),
        ),
      );
    } on AppException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _appleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authActionProvider).isLoading;
    final busy = loading || _googleLoading || _appleLoading;
    final confirmationEmail = _confirmationEmail;
    if (confirmationEmail != null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Voltar',
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Confirme seu e-mail'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.mark_email_read_rounded, size: 52),
                const SizedBox(height: 20),
                Text(
                  'Enviamos um e-mail de confirmação',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  'Abra a caixa de entrada de $confirmationEmail e toque no link para ativar sua conta RareGister.',
                ),
                const SizedBox(height: 24),
                PrimaryActionButton(
                  label: 'Voltar para o login',
                  onPressed: () => context.go('/login'),
                  icon: Icons.arrow_back_rounded,
                ),
                TextButton(
                  onPressed: () => setState(() => _confirmationEmail = null),
                  child: const Text('Corrigir e-mail'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/onboarding'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Cadastro'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Crie seu perfil',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              validator: (v) => Validators.requiredText(v, 'nome', max: 60),
              decoration: const InputDecoration(labelText: 'Nome de exibição'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _username,
              validator: Validators.username,
              decoration: const InputDecoration(labelText: 'Nome de usuário'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              validator: Validators.email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              validator: Validators.password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Senha'),
            ),
            const SizedBox(height: 20),
            PrimaryActionButton(
              label: 'Criar conta',
              loading: loading,
              onPressed: busy ? null : _submit,
              icon: Icons.person_add_alt_1_rounded,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child:
                      Text('ou', style: Theme.of(context).textTheme.bodySmall),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: busy ? null : _signInWithGoogle,
              icon: _googleLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.account_circle_rounded),
              label: const Text('Continuar com Google'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy ? null : _signInWithApple,
              icon: _appleLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.apple),
              label: const Text('Continuar com Apple'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Já tenho conta'),
            ),
          ],
        ),
      ),
    );
  }
}
