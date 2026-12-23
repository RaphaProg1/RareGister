import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/widgets.dart';
import '../../../l10n/generated/app_localizations.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/services/supabase_service.dart';

class AuthRepository {
  AuthRepository(this.locale);
  final Locale Function() locale;
  AppLocalizations get copy => lookupAppLocalizations(locale());
  static const _googleRedirectUrl = 'raregister://login-callback';
  static const _emailConfirmationRedirectUrl =
      'https://raregister.netlify.app/auth/callback';
  static const _resetPasswordRedirectUrl =
      'https://raregister.netlify.app/reset-password';

  SupabaseClient get _client => SupabaseService.client;

  Stream<AuthState> get authStateChanges {
    if (!SupabaseService.isConfigured) return const Stream.empty();
    return _client.auth.onAuthStateChange;
  }

  Session? get currentSession =>
      SupabaseService.isConfigured ? _client.auth.currentSession : null;

  User? get currentUser =>
      SupabaseService.isConfigured ? currentSession?.user : null;

  Future<void> signUp({
    required String displayName,
    required String username,
    required String email,
    required String password,
  }) async {
    _guardConfig();
    try {
      await _client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: _emailConfirmationRedirectUrl,
        data: {
          'ui_locale': locale().toLanguageTag(),
          'display_name': displayName.trim(),
          'username': username.trim().toLowerCase(),
        },
      );
    } on AuthException catch (error) {
      throw AppException(_authMessage(error.message));
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    _guardConfig();
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (error) {
      throw AppException(_authMessage(error.message));
    }
  }

  Future<void> signInWithGoogle() async {
    await _signInWithOAuth(
      provider: OAuthProvider.google,
      providerName: 'Google',
      unavailableMessage:
          'Não foi possível abrir o login do Google neste aparelho.',
    );
  }

  Future<void> signInWithApple() async {
    await _signInWithOAuth(
      provider: OAuthProvider.apple,
      providerName: 'Apple',
      unavailableMessage:
          'Não foi possível abrir o login com Apple neste aparelho.',
    );
  }

  Future<void> _signInWithOAuth({
    required OAuthProvider provider,
    required String providerName,
    required String unavailableMessage,
  }) async {
    _guardConfig();
    try {
      final launched = await _client.auth
          .signInWithOAuth(
            provider,
            redirectTo: _googleRedirectUrl,
          )
          .timeout(const Duration(seconds: 20));
      if (!launched) {
        throw AppException(unavailableMessage);
      }
    } on AuthException catch (error) {
      throw AppException(_authMessage(error.message));
    } on AppException {
      rethrow;
    } catch (_) {
      throw AppException(
        'Não foi possível iniciar o login com $providerName. Confira a configuração do Supabase.',
      );
    }
  }

  Future<void> resetPassword(String email) async {
    _guardConfig();
    try {
      await _client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: Uri.parse(_resetPasswordRedirectUrl).replace(queryParameters: {'lang':locale().toLanguageTag()}).toString(),
      );
    } on AuthException catch (error) {
      throw AppException(_authMessage(error.message));
    }
  }

  Future<void> updatePassword(String password) async {
    _guardConfig();
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
    } on AuthException catch (error) {
      throw AppException(_authMessage(error.message));
    }
  }

  Future<void> signOut() async {
    _guardConfig();
    await _client.auth.signOut();
  }

  void _guardConfig() {
    if (!SupabaseService.isConfigured) {
      throw const AppException(
        'Configure o Supabase no arquivo .env para continuar.',
      );
    }
  }

  String _authMessage(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('email address not authorized')) {
      return 'O Supabase ainda não está autorizado a enviar para esse e-mail. Ative o SMTP personalizado ou teste com um e-mail da equipe do projeto.';
    }
    if (lower.contains('error sending confirmation email') ||
        lower.contains('smtp') ||
        lower.contains('mail') ||
        lower.contains('email provider') ||
        lower.contains('535') ||
        lower.contains('authentication failed')) {
      return 'O Supabase não conseguiu enviar o e-mail de confirmação. Confira host, porta, login SMTP, chave SMTP e remetente no Supabase.';
    }
    if (lower.contains('redirect') || lower.contains('not allowed')) {
      return 'A URL de redirecionamento não está liberada no Supabase. Confira as Redirect URLs em Authentication.';
    }
    if (lower.contains('duplicate') && lower.contains('username')) {
      return 'Esse nome de usuário já está em uso.';
    }
    if (lower.contains('database error') ||
        lower.contains('saving new user') ||
        lower.contains('profiles')) {
      return 'O cadastro chegou no Supabase, mas o perfil não foi criado. Confira se as migrations SQL foram executadas e se o nome de usuário é válido.';
    }
    if (lower.contains('network') || lower.contains('connection')) {
      return 'Não foi possível conectar ao Supabase. Confira sua internet e tente novamente.';
    }
    if (lower.contains('invalid login')) {
      return 'E-mail ou senha incorretos.';
    }
    if (lower.contains('already registered')) {
      return 'Este e-mail já está cadastrado.';
    }
    if (lower.contains('password')) {
      return 'Confira a senha e tente novamente.';
    }
    if (lower.contains('provider') || lower.contains('oauth')) {
      return 'Esse login social ainda não está habilitado no Supabase.';
    }
    return 'Não foi possível autenticar agora. Tente novamente.';
  }
}
