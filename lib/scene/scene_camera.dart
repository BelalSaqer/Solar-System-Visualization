import 'dart:math' as math;
import 'dart:ui' show Offset;

import '../models/planet.dart';
import 'orbits.dart';
import 'projection.dart';
import 'scene_fit.dart';

/// The camera: what it looks at, and how it gets there.
///
/// It eases towards its targets exponentially. That gives the same picture after
/// the same time, whatever the frame rate is.
class SceneCamera {
  static const double minZoom = 0.7;
  static const double maxZoom = 40;
  static const double minTilt = 0.18;
  static const double maxTilt = 1;

  /// Radians per second. A faster fling makes the planets a blur.
  static const double maxSpin = 3;

  static const double initialRotation = -math.pi / 2.4;

  /// Planets are seen more from the side when the camera is near them, so their
  /// bands, continents and rings are visible instead of only a pole.
  static const double _focusTilt = 0.35;

  /// How fast the camera closes in on its target, and how fast a fling dies down.
  static const double _easeRate = 4;
  static const double _spinDecay = 3.9;

  SceneFit _fit;
  Planet? _followed;

  double _rotation = initialRotation;
  double? _rotationTarget;
  double _spin = 0;

  double _tilt;
  double _tiltTarget;

  double _zoom = 1;
  double _zoomTarget = 1;

  /// The world point the camera looks at once it has arrived, and how far it still is from it.
  Offset _anchor = Offset.zero;
  Offset _distanceToAnchor = Offset.zero;

  SceneCamera(this._fit) : _tilt = _fit.tilt, _tiltTarget = _fit.tilt;

  SceneFit get fit => _fit;

  /// The planet that stays in the middle, or null.
  Planet? get followed => _followed;

  double get zoom => _zoom;
  double get tilt => _tilt;
  double get rotation => _rotation;

  bool get _inOverview => _followed == null && _zoomTarget <= 1;

  bool get isMoving =>
      _spin != 0 ||
      _rotationTarget != null ||
      _tilt != _tiltTarget ||
      _zoom != _zoomTarget ||
      _distanceToAnchor != Offset.zero;

  SceneProjection get projection => SceneProjection(
    center: _fit.center,
    scale: _fit.scale * _zoom,
    rotation: _rotation,
    tilt: _tilt,
    pan: _anchor + _distanceToAnchor,
  );

  /// The size of the view changed. What the user looks at stays the same: the
  /// whole system, or a planet in the same relative size.
  void refit(SceneFit fit) {
    final planet = _followed;
    if (planet != null) {
      final change = fit.focusZoom(planet) / _fit.focusZoom(planet);
      _zoom = _clampZoom(_zoom * change);
      _zoomTarget = _clampZoom(_zoomTarget * change);
    } else if (_inOverview) {
      _tilt = _tiltTarget = fit.tilt;
    }
    _fit = fit;
  }

  void follow(Planet planet, double simTime) {
    _followed = planet;
    _moveAnchor(planetPosition(planet, simTime));
    _zoomTarget = _clampZoom(_fit.focusZoom(planet));
    _tiltTarget = _focusTilt;
    _spin = 0;
    _rotationTarget = null;
  }

  void showOverview() {
    _followed = null;
    _moveAnchor(Offset.zero);
    _zoomTarget = 1;
    _tiltTarget = _fit.tilt;
    _spin = 0;
    // The same direction, without unwinding every turn the user has made.
    const turn = 2 * math.pi;
    _rotationTarget = initialRotation + ((_rotation - initialRotation) / turn).round() * turn;
  }

  /// Ends every movement at its target at once.
  void jump() {
    _rotation = _rotationTarget ?? _rotation;
    _rotationTarget = null;
    _spin = 0;
    _tilt = _tiltTarget;
    _zoom = _zoomTarget;
    _distanceToAnchor = Offset.zero;
  }

  /// Zooms by [factor]. A followed planet stays in the middle; otherwise the
  /// point under [focus] (screen pixels) stays where it is. With [easing] the
  /// camera glides there; without, it sticks to the fingers of a pinch.
  void zoomBy(double factor, {Offset? focus, bool easing = true}) {
    final before = easing ? _zoomTarget : _zoom;
    _zoomTarget = _clampZoom(before * factor);
    if (!easing) _zoom = _zoomTarget;
    if (_followed != null) return;

    final atZoomOne = SceneProjection(center: _fit.center, scale: _fit.scale, rotation: _rotation, tilt: _tilt);
    final step = atZoomOne.toWorldStep((focus ?? _fit.center) - _fit.center);
    var anchor = _anchor + step * (1 / before - 1 / _zoomTarget);

    // Zooming out leads back to the Sun, so the system can't get lost.
    final reach = _fit.systemRadius * math.max(0, 1 - 1 / _zoomTarget);
    if (anchor.distance > reach) anchor = Offset.fromDirection(anchor.direction, reach);
    if (easing) {
      _moveAnchor(anchor);
    } else {
      _anchor = anchor;
    }
  }

  /// A drag over [pixels]. The near side of the system moves with the finger.
  void drag(Offset pixels) {
    _spin = 0;
    _rotationTarget = null;
    _rotation += pixels.dx * _radiansPerPixel;
    _tilt = (_tilt + pixels.dy * 1.5 / _shortestSide).clamp(minTilt, maxTilt);
    _tiltTarget = _tilt;
  }

  /// The finger left the screen at [pixelsPerSecond].
  void fling(double pixelsPerSecond) => _spin = (pixelsPerSecond * _radiansPerPixel).clamp(-maxSpin, maxSpin);

  void stopSpin() => _spin = 0;

  /// Moves the camera on by [dt] seconds. [simTime] says where the followed planet is.
  void advance(double dt, double simTime) {
    final planet = _followed;
    if (planet != null) _anchor = planetPosition(planet, simTime);

    final left = math.exp(-_easeRate * dt);
    _tilt = _ease(_tilt, _tiltTarget, left, 1e-4);
    // Zoom in equal factors, not in equal steps, looks even.
    _zoom = math.exp(_ease(math.log(_zoom), math.log(_zoomTarget), left, 1e-4));
    if ((_zoom / _zoomTarget - 1).abs() < 1e-9) _zoom = _zoomTarget;
    _distanceToAnchor *= left;
    if (_distanceToAnchor.distance * _fit.scale * _zoom < 0.05) _distanceToAnchor = Offset.zero;

    final rotationTarget = _rotationTarget;
    if (rotationTarget != null) {
      _rotation = _ease(_rotation, rotationTarget, left, 1e-4);
      if (_rotation == rotationTarget) _rotationTarget = null;
    }
    if (_spin != 0) {
      final spinLeft = math.exp(-_spinDecay * dt);
      _rotation += _spin * (1 - spinLeft) / _spinDecay;
      _spin *= spinLeft;
      if (_spin.abs() < 0.005) _spin = 0;
    }
  }

  double get _shortestSide => math.max(_fit.area.shortestSide, 1);

  double get _radiansPerPixel => math.pi / _shortestSide;

  static double _clampZoom(double zoom) => zoom.clamp(minZoom, maxZoom);

  static double _ease(double value, double target, double left, double tolerance) {
    final distance = (value - target) * left;
    return distance.abs() < tolerance ? target : target + distance;
  }

  /// Looks at another point from now on, without a jump in the picture.
  void _moveAnchor(Offset anchor) {
    _distanceToAnchor += _anchor - anchor;
    _anchor = anchor;
  }
}
