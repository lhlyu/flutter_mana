import 'package:flutter/widgets.dart';
import 'package:flutter_mana/flutter_mana.dart';

import '../../../ui/kit_ui.dart';
import 'screen_pixel_grabber.dart';

class ColorSuckerBarrier extends StatefulWidget {
  const ColorSuckerBarrier({
    super.key,
    this.magnification = 10,
    this.onColorChanged,
  });
  final double magnification;
  final ValueChanged<Color>? onColorChanged;
  @override
  State<ColorSuckerBarrier> createState() => _ColorSuckerBarrierState();
}

class _ColorSuckerBarrierState extends State<ColorSuckerBarrier> {
  late final _grabber = ScreenPixelGrabber(
    repaintBoundaryKey: ManaScope.read(context).rootKey,
  );
  Offset? _position;
  Object? _error;
  int _generation = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _captureAndSample();
    });
  }

  @override
  void dispose() {
    _generation++;
    _grabber.dispose();
    super.dispose();
  }

  Offset _clampedPosition(Size size) {
    final raw = _position ?? size.center(Offset.zero);
    return Offset(raw.dx.clamp(0, size.width), raw.dy.clamp(0, size.height));
  }

  void _emitCurrentColor() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final position = box.localToGlobal(_clampedPosition(box.size));
    final color = _grabber.getColorAt(position);
    if (color != null) widget.onColorChanged?.call(color);
  }

  Future<void> _captureAndSample() async {
    final generation = ++_generation;
    try {
      await _grabber.captureImage(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
      if (!mounted || generation != _generation) return;
      if (_error != null) setState(() => _error = null);
      _emitCurrentColor();
    } catch (error) {
      if (mounted && generation == _generation) setState(() => _error = error);
    }
  }

  void _move(Offset position, {bool liveSample = false}) {
    final box = context.findRenderObject() as RenderBox;
    setState(() {
      _position = Offset(
        position.dx.clamp(0, box.size.width),
        position.dy.clamp(0, box.size.height),
      );
    });
    if (liveSample) _emitCurrentColor();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final position = _clampedPosition(constraints.biggest);
      return GestureDetector(
        behavior: .opaque,
        onTapUp: (details) {
          _move(details.localPosition);
          _captureAndSample();
        },
        onPanStart: (details) {
          _move(details.localPosition, liveSample: true);
          _captureAndSample();
        },
        onPanUpdate: (details) =>
            _move(details.localPosition, liveSample: true),
        onPanEnd: (_) => _emitCurrentColor(),
        onPanCancel: _emitCurrentColor,
        child: Stack(
          children: [
            Positioned(
              left: position.dx - 45,
              top: position.dy - 45,
              child: IgnorePointer(
                child: RawMagnifier(
                  size: const Size(90, 90),
                  magnificationScale: widget.magnification,
                  decoration: const MagnifierDecoration(
                    shape: CircleBorder(
                      side: BorderSide(color: KitStyle.accent, width: 2),
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        border: Border.all(color: KitStyle.accent),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_error case final error?)
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: Text(
                  '$error',
                  style: const TextStyle(color: KitStyle.danger),
                ),
              ),
          ],
        ),
      );
    },
  );
}
