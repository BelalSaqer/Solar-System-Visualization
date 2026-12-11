import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/render/belt_layer.dart';
import 'package:solar_system_flutter/scene/projection.dart';

void main() {
  final projection = SceneProjection(center: const Offset(200, 200), scale: 4, rotation: 0, tilt: 0.6);

  test('the belt stays as plain dots when its sprites cannot be made', () async {
    final belt = BeltLayer(createAtlas: (_) => Future.error(StateError('No GPU memory')));
    var ready = 0;
    await belt.useMaps(const [], () => ready++);
    expect(ready, 0);

    final recorder = PictureRecorder();
    belt.paint(Canvas(recorder), projection, 0);
    recorder.endRecording().dispose();
    belt.dispose();
  });
}
