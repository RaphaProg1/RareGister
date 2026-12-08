import 'package:flutter_test/flutter_test.dart';
import 'package:raregister/features/posts/data/post_repository.dart';

void main() {
  test('CreatePostInput maps user-owned post payload', () {
    const input = CreatePostInput(
      make: 'Nissan',
      model: 'Skyline GT-R',
      year: 1999,
      category: 'JDM',
      rarity: 'Lendario',
      latitude: -23.55,
      longitude: -46.63,
    );

    final map = input.toMap('user-id');

    expect(map['user_id'], 'user-id');
    expect(map['make'], 'Nissan');
    expect(map['model'], 'Skyline GT-R');
    expect(map['category'], 'JDM');
    expect(map['rarity'], 'Lendario');
  });
}
