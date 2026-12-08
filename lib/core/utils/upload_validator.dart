import '../constants/app_constants.dart';

class UploadValidator {
  const UploadValidator._();

  static const imageExtensions = {'jpg', 'jpeg', 'png', 'webp'};
  static const videoExtensions = {'mp4', 'mov', 'webm'};
  static const allowedExtensions = {...imageExtensions, ...videoExtensions};
  static const maxVideoBytes = 50 * 1024 * 1024;

  static String? validate({
    required String fileName,
    required int bytes,
    required int currentCount,
  }) {
    if (currentCount >= AppConstants.maxPostImages) {
      return 'Você pode enviar até ${AppConstants.maxPostImages} mídias.';
    }
    final ext = fileName.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      return 'Formato não permitido. Use JPG, PNG, WEBP, MP4, MOV ou WEBM.';
    }
    if (isVideo(fileName) && bytes > maxVideoBytes) {
      return 'Vídeo muito grande. Limite de 50 MB.';
    }
    if (isImage(fileName) && bytes > AppConstants.maxImageBytes) {
      return 'Imagem muito grande. Limite de 7 MB.';
    }
    return null;
  }

  static bool isVideo(String fileName) {
    return videoExtensions.contains(fileName.split('.').last.toLowerCase());
  }

  static bool isImage(String fileName) {
    return imageExtensions.contains(fileName.split('.').last.toLowerCase());
  }
}
