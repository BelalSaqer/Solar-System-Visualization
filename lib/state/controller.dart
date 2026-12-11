import 'package:flutter/foundation.dart';

/// A [ChangeNotifier] for state that outlives the widgets showing it and waits
/// on slow calls: a result that arrives after [dispose] is ignored.
abstract class Controller extends ChangeNotifier {
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Runs storage work whose failure must not disturb the user: losing a saved
  /// preference is no reason to interrupt a quiz.
  @protected
  Future<T?> attempt<T>(Future<T?> Function() work) async {
    try {
      return await work();
    } on Object catch (error) {
      debugPrint('Preferences are unavailable: $error');
      return null;
    }
  }
}
