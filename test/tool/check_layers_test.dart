import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_layers.dart';

void main() {
  test('allows what a layer may use', () {
    expect(layerViolations('scene/camera.dart', "import 'dart:ui';\nimport '../models/planet.dart';"), isEmpty);
    expect(layerViolations('main.dart', "import 'package:http/http.dart';"), isEmpty);
  });

  test('refuses widgets in the maths, and the network in widgets', () {
    expect(layerViolations('scene/camera.dart', "import 'package:material_ui/material_ui.dart';"), hasLength(1));
    expect(layerViolations('widgets/chat_panel.dart', "import '../services/chat_service.dart';"), hasLength(1));
    expect(
      layerViolations('widgets/a.dart', "import 'package:solar_system_flutter/services/chat_service.dart';"),
      hasLength(1),
    );
  });

  test('lets widgets use the texts, and keeps the layers below free of them', () {
    const texts = "import '../l10n/l10n.dart';";
    expect(layerViolations('widgets/a.dart', texts), isEmpty);
    for (final layer in ['models', 'data', 'scene', 'render', 'services', 'state']) {
      expect(layerViolations('$layer/a.dart', texts), hasLength(1), reason: layer);
    }
  });

  test('refuses a folder nobody wrote rules for', () {
    expect(layerViolations('helpers/a.dart', ''), hasLength(1));
  });
}
