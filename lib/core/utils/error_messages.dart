import '../errors/app_exception.dart';

String friendlyError(Object error) {
  if (error is AppException) return error.message;
  final message = error.toString().replaceFirst('Exception: ', '');
  if (message.length <= 180) return message;
  return '${message.substring(0, 180)}...';
}
