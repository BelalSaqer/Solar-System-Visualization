import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/render/texture_store.dart';

const _good = 'assets/textures/2k_mars.jpg';
const _broken = 'assets/textures/2k_venus_surface.jpg';

/// Fails for [_broken] as long as [failuresLeft] is above zero.
class _Bundle extends CachingAssetBundle {
  int failuresLeft;
  int requestsForBroken = 0;

  _Bundle(this.failuresLeft);

  @override
  Future<ByteData> load(String key) async {
    if (key == _broken) {
      requestsForBroken++;
      if (failuresLeft-- > 0) throw StateError('the connection is gone');
    }
    return ByteData.sublistView(File(key).readAsBytesSync());
  }
}

void main() {
  /// Pictures are decoded outside of the test's fake time.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  testWidgets('a picture that fails holds up no other, and is tried again', (tester) async {
    final bundle = _Bundle(2);
    final store = TextureStore(bundle);
    addTearDown(store.dispose);
    var changes = 0;
    store
      ..addListener(() => changes++)
      ..request(_broken, width: 64)
      ..request(_good, width: 64)
      ..request(_good, width: 64);
    await settle(tester);
    expect(store[_good]?.width, 64);
    expect(store[_broken], isNull);
    expect(changes, 1);

    for (final delay in TextureStore.retryDelays.take(2)) {
      await tester.pump(delay);
      await settle(tester);
    }
    expect(store[_broken]?.width, 64);
    expect(bundle.requestsForBroken, 3);
  });

  testWidgets('gives up after a few tries', (tester) async {
    final bundle = _Bundle(100);
    final store = TextureStore(bundle)..request(_broken, width: 64);
    addTearDown(store.dispose);
    await settle(tester);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(minutes: 1));
      await settle(tester);
    }
    expect(bundle.requestsForBroken, 1 + TextureStore.retryDelays.length);
  });

  testWidgets('stops when it is disposed', (tester) async {
    final bundle = _Bundle(100);
    final store = TextureStore(bundle)..request(_broken, width: 64);
    await settle(tester);
    store.dispose();
    await tester.pump(const Duration(minutes: 1));
    expect(bundle.requestsForBroken, 1);
  });
}
