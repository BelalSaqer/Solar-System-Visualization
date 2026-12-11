import 'package:flutter_test/flutter_test.dart';

import '../../tool/build_web.dart';

void main() {
  test('finds a NASA or Google key', () {
    const nasa = 'aB3dEfGh1jKlMnOpQrStUvWxYz0123456789abcd';
    final google = 'AIza${'x' * 35}';
    expect(keysIn('a="$nasa";b=\'$google\''), {nasa, google});
  });

  test('leaves long names and hashes of other lengths alone', () {
    expect(keysIn('"SlottedMultiChildRenderObjectWidgetMixin"'), isEmpty);
    expect(keysIn('"${'a1' * 32}"'), isEmpty);
    expect(keysIn('"https://science.nasa.gov/wp-json/wp/v2/apod-basic"'), isEmpty);
    expect(keysIn('"engineRevision":"${'0a1b2c3d4e' * 4}"'), isEmpty, reason: 'a git commit hash');
  });
}
