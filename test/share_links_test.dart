import 'package:flutter_test/flutter_test.dart';
import 'package:raregister/core/utils/share_links.dart';

void main() {
  test('postText shares a clickable web link only', () {
    final text = ShareLinks.postText(title: 'Supra MK4', postId: 'post-123');

    expect(text, contains('https://raregister.netlify.app/posts/post-123'));
    expect(text, isNot(contains('raregister://')));
  });
}
