import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../runtime/mana_controller.dart';
import '../../runtime/mana_scope.dart';

class FloatingButtonController {
  FloatingButtonController(BuildContext context)
    : runtime = ManaScope.read(context) {
    _updateMetrics(context);
    _lastButtonSize = _buttonSize;
    _lastPosition = runtime.state.settings.buttonPosition;
    runtime.addListener(_settingsChanged);
    offset.value =
        runtime.state.settings.buttonPosition ??
        Offset(
          _windowSize.width - _buttonSize - 10,
          _windowSize.height - _buttonSize - 100,
        );
    _clampAndUpdate();
  }

  final ManaController runtime;
  Size _windowSize = .zero;
  EdgeInsets _safePadding = .zero;
  late double _lastButtonSize;
  Offset? _lastPosition;
  final offset = ValueNotifier(Offset.zero);
  double get _buttonSize => runtime.state.settings.buttonSize;

  void _updateMetrics(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    var padding = media.padding;
    final root = runtime.rootKey.currentContext?.findRenderObject();
    if (root is RenderBox && root.attached && root.hasSize) {
      final origin = root.localToGlobal(Offset.zero);
      final view = View.of(context);
      final viewport = view.physicalSize / view.devicePixelRatio;
      padding = EdgeInsets.fromLTRB(
        math.max(0, padding.left - origin.dx),
        math.max(0, padding.top - origin.dy),
        math.max(0, padding.right - (viewport.width - origin.dx - size.width)),
        math.max(
          0,
          padding.bottom - (viewport.height - origin.dy - size.height),
        ),
      );
    }
    _windowSize = size;
    _safePadding = EdgeInsets.fromLTRB(
      padding.left.clamp(0, size.width),
      padding.top.clamp(0, size.height),
      padding.right.clamp(0, math.max(0, size.width - padding.left)),
      padding.bottom.clamp(0, math.max(0, size.height - padding.top)),
    );
  }

  void updateContext(BuildContext context) {
    _updateMetrics(context);
    _clampAndUpdate();
  }

  void _settingsChanged() {
    final position = runtime.state.settings.buttonPosition;
    final moved = position != _lastPosition;
    if (_buttonSize == _lastButtonSize && !moved) return;
    _lastButtonSize = _buttonSize;
    _lastPosition = position;
    if (moved && position != null) offset.value = position;
    _clampAndUpdate();
  }

  void _clampAndUpdate() {
    final maxX = math.max(0.0, _windowSize.width - _buttonSize);
    final maxY = math.max(0.0, _windowSize.height - _buttonSize);
    final marginLeft = math.min(math.max(10.0, _safePadding.left + 10.0), maxX);
    final marginRight = math.min(
      math.max(10.0, _safePadding.right + 10.0),
      maxX,
    );
    final minX = math.min(marginLeft, maxX / 2);
    final maxAllowedX = math.max(minX, maxX - marginRight);
    final marginTop = math.min(
      math.max(16.0, _safePadding.top + 10.0),
      maxY / 2,
    );
    final marginBottom = math.min(
      math.max(16.0, _safePadding.bottom + 10.0),
      maxY / 2,
    );
    final minY = marginTop;
    final maxAllowedY = math.max(minY, maxY - marginBottom);
    final x = offset.value.dx + _buttonSize / 2 < _windowSize.width / 2
        ? minX
        : maxAllowedX;
    offset.value = Offset(x, offset.value.dy.clamp(minY, maxAllowedY));
  }

  void handleDragUpdate(DragUpdateDetails details) =>
      offset.value += details.delta;

  void handleDragEnd(DragEndDetails _) => _finishDrag();

  void handleDragCancel() => _finishDrag();

  void _finishDrag() {
    _clampAndUpdate();
    runtime.updateSettings(buttonPosition: offset.value);
  }

  void onTap() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (runtime.state.activePluginId != null &&
        runtime.state.windowMode == .minimized) {
      runtime.restoreWindow();
    } else {
      runtime.togglePluginPanel();
    }
  }

  void dispose() {
    runtime.removeListener(_settingsChanged);
    offset.dispose();
  }
}
