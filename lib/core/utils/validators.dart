import '../../l10n/generated/app_localizations.dart';
import '../constants/app_constants.dart';

class Validators {
  const Validators._();

  static String? email(String? value, [AppLocalizations? l]) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return l?.enterEmail ?? 'Informe seu e-mail.';
    final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text);
    return ok ? null : l?.invalidEmail ?? 'Use um e-mail válido.';
  }

  static String? password(String? value, [AppLocalizations? l]) {
    final text = value ?? '';
    if (text.length < 8) {
      return l?.shortPassword ?? 'A senha precisa ter pelo menos 8 caracteres.';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(text) || !RegExp(r'\d').hasMatch(text)) {
      return l?.mixedPassword ?? 'Use letras e números na senha.';
    }
    return null;
  }

  static String? username(String? value, [AppLocalizations? l]) {
    final text = value?.trim() ?? '';
    if (!RegExp(AppConstants.usernamePattern).hasMatch(text)) {
      return l?.invalidUsername ??
          'Use 3 a 24 caracteres: letras, números, ponto ou underline.';
    }
    return null;
  }

  static String? requiredText(String? value, String label, {int max = 80}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe $label.';
    if (text.length > max) return '$label deve ter até $max caracteres.';
    return null;
  }

  static String? optionalText(String? value, String label, {int max = 180}) {
    final text = value?.trim() ?? '';
    if (text.length > max) return '$label deve ter até $max caracteres.';
    return null;
  }

  static String? year(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final parsed = int.tryParse(text);
    if (parsed == null || parsed < 1886 || parsed > DateTime.now().year + 1) {
      return 'Ano inválido.';
    }
    return null;
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 13) {
      return 'Informe telefone com DDD.';
    }
    return null;
  }

  static String? optionalUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null || uri.host.isEmpty) {
      return 'Informe um link válido.';
    }
    if (uri.scheme != 'https' && uri.scheme != 'http') {
      return 'Use um link começando com http ou https.';
    }
    return null;
  }

  static String? requiredUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe um link.';
    return optionalUrl(text);
  }
}
