import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/planet.dart';
import '../render/solar_system_painter.dart';
import '../render/texture_store.dart';
import '../scene/solar_scene.dart';
import '../state/home_controller.dart' show CameraRequest;
import '../theme/app_theme.dart';
import 'zoom_buttons.dart';

/// The moving solar system, with its gestures and zoom buttons.
class SolarSystemView extends StatefulWidget {
  final List<Planet> planets;
  final Planet selectedPlanet;
  final ValueChanged<Planet> onSelectPlanet;

  /// Whether the planets move along their orbits.
  final bool orbiting;

  /// The camera follows the latest request. A new object is a new request.
  final CameraRequest cameraRequest;

  /// The edges of this view that are covered by other widgets. The system is
  /// centred in the rest, and the zoom buttons stay out of them too.
  final EdgeInsets obscured;

  const SolarSystemView({
    super.key,
    required this.planets,
    required this.selectedPlanet,
    required this.onSelectPlanet,
    required this.orbiting,
    required this.cameraRequest,
    this.obscured = EdgeInsets.zero,
  });

  @override
  State<SolarSystemView> createState() => _SolarSystemViewState();
}

/// Tells the painter that the scene has changed, without rebuilding any widget.
class _Repaint extends ChangeNotifier {
  void call() => notifyListeners();
}

class _SolarSystemViewState extends State<SolarSystemView> with SingleTickerProviderStateMixin {
  static const double _buttonZoom = 1.6;
  static const double _keyStep = 24;

  final _Repaint _repaint = _Repaint();
  final FocusNode _focusNode = FocusNode(debugLabel: 'Solar system');
  late final Ticker _ticker = createTicker(_onTick);
  late SolarScene _scene;
  SceneLayers? _layers;

  Duration _lastTick = Duration.zero;
  double _lastPinchScale = 1;

  double _sinceSemantics = 0;
  int _semanticsVersion = 0;

  @override
  void initState() {
    super.initState();
    _createScene();
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _layers ??= _createLayers();
  }

  @override
  void didUpdateWidget(covariant SolarSystemView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.planets, oldWidget.planets)) {
      _layers?.dispose();
      _layers = _createLayers();
      _createScene();
    } else if (!identical(widget.cameraRequest, oldWidget.cameraRequest)) {
      _show(widget.cameraRequest.planetName);
    }
    _wake();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _layers?.dispose();
    _repaint.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// The first layout gives the scene its real size.
  void _createScene() => _scene = SolarScene(widget.planets, Rect.zero)
    ..show(widget.cameraRequest.planetName)
    ..camera.jump();

  SceneLayers _createLayers() =>
      SceneLayers(TextureStore(DefaultAssetBundle.of(context)), widget.planets, _repaint.call);

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  void _show(String? planetName) {
    _scene.show(planetName);
    _cameraHasNewTarget();
  }

  void _zoom(double factor, {Offset? focus}) {
    _scene.camera.zoomBy(factor, focus: focus);
    _cameraHasNewTarget();
  }

  void _drag(Offset pixels) {
    _scene.camera.drag(pixels);
    _sceneChanged();
  }

  void _cameraHasNewTarget() {
    if (_reduceMotion) _scene.camera.jump();
    _sceneChanged();
  }

  void _sceneChanged() {
    _repaint();
    _wake();
  }

  /// Frames are only made while something moves. See [_onTick].
  void _wake() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    // After a long pause (a hidden tab) the planets go on where they were.
    final dt = math.min((elapsed - _lastTick).inMicroseconds / 1e6, 0.25);
    _lastTick = elapsed;
    _scene.advance(dt, orbiting: widget.orbiting);
    _repaint();

    final stopping = !widget.orbiting && !_scene.camera.isMoving;
    if (stopping) _ticker.stop();
    _updateSemantics(dt, now: stopping);
  }

  /// Moving the buttons of a screen reader is expensive, so it happens once per
  /// second, and only when there is a screen reader.
  void _updateSemantics(double dt, {required bool now}) {
    _sinceSemantics += dt;
    if (!SemanticsBinding.instance.semanticsEnabled || !(now || _sinceSemantics >= 1)) return;
    _sinceSemantics = 0;
    setState(() => _semanticsVersion++);
  }

  void _onTapUp(TapUpDetails details) {
    final planet = _scene.planetAt(details.localPosition);
    if (planet != null) widget.onSelectPlanet(planet);
  }

  void _onScaleStart(ScaleStartDetails details) {
    _lastPinchScale = 1;
    _scene.camera.stopSpin();
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.scale != _lastPinchScale) {
      _scene.camera.zoomBy(details.scale / _lastPinchScale, focus: details.localFocalPoint, easing: false);
      _lastPinchScale = details.scale;
    }
    _drag(details.focalPointDelta);
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (_reduceMotion) return;
    _scene.camera.fling(details.velocity.pixelsPerSecond.dx);
    _wake();
  }

  /// Mouse wheel, and on the web also scrolling or pinching on a trackpad.
  void _onPointerSignal(PointerSignalEvent event) {
    final factor = switch (event) {
      PointerScrollEvent() => math.exp(-event.scrollDelta.dy / 400),
      PointerScaleEvent() => event.scale,
      _ => null,
    };
    if (factor == null || factor == 1) return;
    // Only one widget may react to a wheel turn. The resolver picks it.
    GestureBinding.instance.pointerSignalResolver.register(event, (_) => _zoom(factor, focus: event.localPosition));
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    final shortcut = keyboard.isControlPressed || keyboard.isMetaPressed || keyboard.isAltPressed;
    if (event is KeyUpEvent || shortcut) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.add || LogicalKeyboardKey.equal || LogicalKeyboardKey.numpadAdd:
        _zoom(_buttonZoom);
      case LogicalKeyboardKey.minus || LogicalKeyboardKey.numpadSubtract:
        _zoom(1 / _buttonZoom);
      case LogicalKeyboardKey.digit0 || LogicalKeyboardKey.numpad0:
        _show(null);
      case LogicalKeyboardKey.arrowLeft:
        _drag(const Offset(-_keyStep, 0));
      case LogicalKeyboardKey.arrowRight:
        _drag(const Offset(_keyStep, 0));
      case LogicalKeyboardKey.arrowUp:
        _drag(const Offset(0, -_keyStep));
      case LogicalKeyboardKey.arrowDown:
        _drag(const Offset(0, _keyStep));
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: context.l10n.solarSystem,
          child: Focus(
            focusNode: _focusNode,
            onKeyEvent: _onKeyEvent,
            child: Listener(
              onPointerSignal: _onPointerSignal,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // The painter offers a button for each planet instead.
                excludeFromSemantics: true,
                onTapUp: _onTapUp,
                onScaleStart: _onScaleStart,
                onScaleUpdate: _onScaleUpdate,
                onScaleEnd: _onScaleEnd,
                child: _buildCanvas(),
              ),
            ),
          ),
        ),
        Padding(
          padding: widget.obscured.add(const EdgeInsetsDirectional.only(end: 8, bottom: 12)),
          child: LayoutBuilder(
            builder: (context, constraints) => Align(
              // A high view has free space below the system.
              alignment: constraints.maxHeight > constraints.maxWidth
                  ? AlignmentDirectional.bottomEnd
                  : AlignmentDirectional.centerEnd,
              child: ZoomButtons(
                onZoomIn: () => _zoom(_buttonZoom),
                onZoomOut: () => _zoom(1 / _buttonZoom),
                onReset: () => _show(null),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCanvas() {
    return LayoutBuilder(
      builder: (context, constraints) {
        _scene.fitTo(widget.obscured.deflateRect(Offset.zero & constraints.biggest));
        return ListenableBuilder(
          listenable: _focusNode,
          builder: (context, canvas) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: _focusNode.hasFocus ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2) : null,
            ),
            child: canvas,
          ),
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: SolarSystemPainter(
                scene: _scene,
                layers: _layers!,
                content: context.content,
                textDirection: Directionality.of(context),
                fontFamily: ownFontOf(context),
                selectedPlanet: widget.selectedPlanet.name,
                onSelectPlanet: widget.onSelectPlanet,
                textScaler: MediaQuery.textScalerOf(context),
                semanticsVersion: _semanticsVersion,
                repaint: _repaint,
              ),
            ),
          ),
        );
      },
    );
  }
}
