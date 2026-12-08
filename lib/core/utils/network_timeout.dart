import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors/app_exception.dart';

class NetworkTimeout {
  const NetworkTimeout._();

  static const duration = Duration(seconds: 12);

  static Future<T> run<T>(
    Future<T> future, {
    String message =
        'A conexao demorou demais. Confira sua internet e tente novamente.',
  }) async {
    try {
      return await future.timeout(
        duration,
        onTimeout: () => throw AppException(message),
      );
    } on AppException {
      rethrow;
    } on PostgrestException catch (error) {
      throw AppException(_postgrestMessage(error, fallback: message));
    } on StorageException catch (error) {
      throw AppException(error.message);
    } on AuthException catch (error) {
      throw AppException(error.message);
    } on TimeoutException {
      throw AppException(message);
    }
  }

  static String _postgrestMessage(
    PostgrestException error, {
    required String fallback,
  }) {
    final text = '${error.message} ${error.details ?? ''}'.toLowerCase();
    final realError = _compactPostgrestError(error);
    if (text.contains('relationship') || text.contains('schema cache')) {
      return 'O app nao conseguiu ler os relacionamentos do Supabase. Erro real: $realError';
    }
    if (text.contains('permission') || text.contains('rls')) {
      return 'O Supabase bloqueou essa acao pelas politicas de seguranca. Erro real: $realError';
    }
    if (text.contains('jwt') || text.contains('token')) {
      return 'Sua sessao expirou. Erro real: $realError';
    }
    return error.message.isEmpty ? fallback : error.message;
  }

  static String _compactPostgrestError(PostgrestException error) {
    final details = error.details?.toString();
    final parts = [
      if (error.code != null && error.code!.isNotEmpty) error.code,
      if (error.message.isNotEmpty) error.message,
      if (details != null && details.isNotEmpty) details,
      if (error.hint != null && error.hint!.isNotEmpty) error.hint,
    ];
    final message = parts.join(' - ');
    if (message.length <= 260) return message;
    return '${message.substring(0, 260)}...';
  }
}
