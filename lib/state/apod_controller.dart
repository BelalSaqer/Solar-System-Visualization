import '../models/apod_entry.dart';
import '../services/apod_service.dart';
import '../services/service_exception.dart';
import 'controller.dart';

sealed class ApodState {
  const ApodState();
}

class ApodLoading extends ApodState {
  const ApodLoading();
}

class ApodLoaded extends ApodState {
  final ApodEntry entry;

  const ApodLoaded(this.entry);
}

class ApodFailed extends ApodState {
  /// Written for the user.
  final String message;

  const ApodFailed(this.message);
}

/// NASA's picture of the day. Nothing is fetched until [open] is called.
class ApodController extends Controller {
  final ApodService _service;
  final DateTime Function() _now;

  ApodController(this._service, {this._now = DateTime.now});

  ApodState _state = const ApodLoading();
  ApodState get state => _state;

  bool _fetching = false;
  DateTime? _loadedAt;

  /// Called when the panel is shown. Fetches again after a failure, and when there
  /// may be a newer picture: NASA changes it at midnight in Washington, so in Europe
  /// or Asia the day can be hours old before its picture is there.
  void open() {
    if (_state case ApodLoaded(:final entry)) {
      final now = _now();
      final isTodays = !entry.date.isBefore(DateTime(now.year, now.month, now.day));
      final checkedRecently = now.difference(_loadedAt!) < const Duration(hours: 1);
      if (isTodays || checkedRecently) return;
    }
    retry();
  }

  Future<void> retry() async {
    if (_fetching) return;
    _fetching = true;
    _state = const ApodLoading();
    notifyListeners();
    try {
      _state = ApodLoaded(await _service.fetchLatest());
      _loadedAt = _now();
    } on ServiceException catch (error) {
      _state = ApodFailed(error.message);
    } finally {
      _fetching = false;
      notifyListeners();
    }
  }
}
