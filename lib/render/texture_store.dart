import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Loads the pictures one by one and tells its listeners about each arrival.
///
/// Nothing waits for the pictures: whoever draws asks [operator []] and draws
/// something plain while it returns null. A picture that fails is tried again a
/// few times, quietly, because the scene works without it.
class TextureStore extends ChangeNotifier {
  static const List<Duration> retryDelays = [Duration(seconds: 2), Duration(seconds: 6), Duration(seconds: 18)];

  final AssetBundle _bundle;
  final Map<String, ui.Image> _images = {};
  final Set<String> _requested = {};
  final Set<Timer> _retries = {};
  bool _disposed = false;

  TextureStore(this._bundle);

  ui.Image? operator [](String? path) => _images[path];

  /// Loads the picture at [path], decoded [width] pixels wide to save memory.
  void request(String path, {required int width}) {
    if (_requested.add(path)) unawaited(_load(path, width, 0));
  }

  Future<void> _load(String path, int width, int failures) async {
    final ui.Image image;
    try {
      image = await _decode(path, width);
    } catch (error) {
      debugPrint('Texture $path failed: $error');
      if (!_disposed && failures < retryDelays.length) _retryLater(path, width, failures);
      return;
    }
    if (_disposed) {
      image.dispose();
      return;
    }
    _images[path] = image;
    notifyListeners();
  }

  void _retryLater(String path, int width, int failures) {
    late final Timer timer;
    timer = Timer(retryDelays[failures], () {
      _retries.remove(timer);
      unawaited(_load(path, width, failures + 1));
    });
    _retries.add(timer);
  }

  Future<ui.Image> _decode(String path, int width) async {
    final buffer = await _bundle.loadBuffer(path);
    final codec = await ui.instantiateImageCodecFromBuffer(buffer, targetWidth: width, allowUpscaling: false);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final timer in _retries) {
      timer.cancel();
    }
    for (final image in _images.values) {
      image.dispose();
    }
    super.dispose();
  }
}
