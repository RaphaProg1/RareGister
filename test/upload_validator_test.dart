import 'package:flutter_test/flutter_test.dart';
import 'package:raregister/core/constants/app_constants.dart';
import 'package:raregister/core/utils/upload_validator.dart';

void main() {
  test('UploadValidator accepts supported image under limit', () {
    expect(
      UploadValidator.validate(
        fileName: 'supra.jpg',
        bytes: 1024,
        currentCount: 0,
      ),
      isNull,
    );
  });

  test('UploadValidator accepts supported video under limit', () {
    expect(
      UploadValidator.validate(
        fileName: 'supra.mp4',
        bytes: 10 * 1024 * 1024,
        currentCount: 0,
      ),
      isNull,
    );
    expect(UploadValidator.isVideo('supra.mp4'), isTrue);
  });

  test('UploadValidator rejects unsupported format, size and count', () {
    expect(
      UploadValidator.validate(
        fileName: 'script.exe',
        bytes: 1024,
        currentCount: 0,
      ),
      isNotNull,
    );
    expect(
      UploadValidator.validate(
        fileName: 'car.png',
        bytes: AppConstants.maxImageBytes + 1,
        currentCount: 0,
      ),
      isNotNull,
    );
    expect(
      UploadValidator.validate(
        fileName: 'car.png',
        bytes: 1024,
        currentCount: AppConstants.maxPostImages,
      ),
      isNotNull,
    );
  });
}
