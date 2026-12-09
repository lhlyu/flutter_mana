import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

enum PluginIcon {
  ruler('#00B878'),
  colorPicker('#FF2D87'),
  device('#2979FF'),
  network('#00B8D9'),
  performance('#39C600'),
  grid('#00BFA5'),
  license('#FFAB00'),
  logs('#9C36FF'),
  memory('#FF5733'),
  package('#FF9100'),
  screen('#009DFF'),
  preferences('#E800C6'),
  code('#7047FF'),
  touch('#FF3D70'),
  visual('#FF7800'),
  inspector('#536DFE'),
  demo('#C62BFF');

  const PluginIcon(this.accent);
  final String accent;

  Color get accentColor =>
      Color(0xFF000000 | int.parse(accent.substring(1), radix: 16));

  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !size.width.isFinite || !size.height.isFinite) return;
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    final base = accentColor;

    Paint stroke([Color? color, double width = 3.2]) => Paint()
      ..color = color ?? base
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Paint fill([Color? color]) => Paint()
      ..color = color ?? base
      ..style = PaintingStyle.fill;

    void line(double x1, double y1, double x2, double y2, Paint paint) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);

    void poly(List<Offset> points, Paint paint, {bool close = false}) =>
        canvas.drawPath(Path()..addPolygon(points, close), paint);

    void rrect(double x, double y, double w, double h, double r, Paint paint) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            Radius.circular(r),
          ),
          paint,
        );

    switch (this) {
      case .ruler:
        poly(
          const [
            Offset(10, 9),
            Offset(25, 9),
            Offset(25, 39),
            Offset(55, 39),
            Offset(55, 54),
            Offset(10, 54),
          ],
          fill(),
          close: true,
        );
        final p = stroke(const Color(0xFF005CFF), 3);
        line(19, 16, 25, 16, p);
        line(19, 26, 25, 26, p);
        line(19, 36, 25, 36, p);
        line(25, 47, 25, 54, p);
        line(35, 47, 35, 54, p);
        line(45, 47, 45, 54, p);

      case .colorPicker:
        final p = stroke();
        poly(
          const [
            Offset(34, 22),
            Offset(42, 30),
            Offset(19, 53),
            Offset(9, 55),
            Offset(11, 45),
          ],
          p,
          close: true,
        );
        line(32, 21, 43, 32, p);
        line(17, 44, 29, 32, p);
        final handle = Path()
          ..moveTo(35, 12)
          ..lineTo(40, 7)
          ..arcToPoint(const Offset(48, 7), radius: const Radius.circular(6))
          ..lineTo(57, 16)
          ..arcToPoint(const Offset(57, 24), radius: const Radius.circular(6))
          ..lineTo(52, 29)
          ..close();
        canvas.drawPath(handle, fill());
        canvas.drawCircle(
          const Offset(47, 47),
          6,
          fill(const Color(0xFF00C8F0)),
        );
        canvas.drawCircle(
          const Offset(33, 54),
          4,
          fill(const Color(0xFFFFB300)),
        );

      case .device:
        rrect(17, 6, 30, 52, 7, stroke(base, 4));
        final p = stroke();
        line(27, 12, 37, 12, p);
        line(27, 51, 37, 51, p);
        final bar = stroke(const Color(0xFF00B8D9), 4);
        line(24, 38, 24, 29, bar);
        line(32, 38, 32, 23, bar);
        line(40, 38, 40, 18, bar);

      case .network:
        final p = stroke(base, 4);
        poly(const [
          Offset(24, 32),
          Offset(33, 32),
          Offset(33, 16),
          Offset(41, 16),
        ], p);
        poly(const [Offset(33, 32), Offset(33, 48), Offset(41, 48)], p);
        rrect(6, 23, 18, 18, 5, fill());
        rrect(40, 7, 18, 18, 5, fill(const Color(0xFF2979FF)));
        rrect(40, 39, 18, 18, 5, fill(const Color(0xFF00C67A)));

      case .performance:
        final arc = Path()
          ..moveTo(10, 46)
          ..arcToPoint(
            const Offset(54, 46),
            radius: const Radius.circular(25),
            largeArc: true,
          );
        canvas.drawPath(arc, stroke(base, 5));
        final tick = stroke();
        line(14, 37, 19, 37, tick);
        line(18, 20, 22, 24, tick);
        line(32, 11, 32, 17, tick);
        line(46, 20, 42, 24, tick);
        line(50, 37, 45, 37, tick);
        line(32, 39, 44, 26, stroke(const Color(0xFFFF6D00), 4));
        canvas.drawCircle(
          const Offset(32, 39),
          5,
          fill(const Color(0xFFFF6D00)),
        );
        line(23, 53, 41, 53, stroke(base, 4));

      case .grid:
        final p = stroke(base, 4);
        line(22, 8, 22, 56, p);
        line(42, 8, 42, 56, p);
        line(8, 22, 56, 22, p);
        line(8, 42, 56, 42, p);
        rrect(27, 27, 10, 10, 2, fill());
        canvas.drawCircle(
          const Offset(52, 12),
          4,
          fill(const Color(0xFF2979FF)),
        );

      case .license:
        final p = stroke();
        poly(const [
          Offset(28, 55),
          Offset(12, 55),
          Offset(12, 7),
          Offset(44, 7),
          Offset(44, 24),
        ], p);
        line(20, 17, 36, 17, p);
        line(20, 26, 32, 26, p);
        line(20, 35, 25, 35, p);
        poly(const [
          Offset(34, 45),
          Offset(31, 58),
          Offset(41, 53),
          Offset(51, 58),
          Offset(48, 45),
        ], stroke(const Color(0xFFFF6D00)));
        canvas.drawCircle(
          const Offset(41, 37),
          11,
          stroke(const Color(0xFFFF6D00), 4),
        );
        poly(const [
          Offset(36, 37),
          Offset(39, 40),
          Offset(45, 34),
        ], stroke(const Color(0xFF00B878)));

      case .logs:
        final p = stroke(base, 4);
        line(24, 11, 54, 11, p);
        line(24, 25, 46, 25, p);
        line(24, 39, 54, 39, p);
        line(24, 53, 46, 53, p);
        canvas.drawCircle(const Offset(11, 11), 4, fill());
        canvas.drawCircle(
          const Offset(11, 25),
          4,
          fill(const Color(0xFF00B8D9)),
        );
        canvas.drawCircle(
          const Offset(11, 39),
          4,
          fill(const Color(0xFFFFAB00)),
        );
        canvas.drawCircle(
          const Offset(11, 53),
          4,
          fill(const Color(0xFFFF3D57)),
        );

      case .memory:
        final pin = stroke();
        for (final v in const [22.0, 32.0, 42.0]) {
          line(v, 7, v, 17, pin);
          line(v, 47, v, 57, pin);
          line(7, v, 17, v, pin);
          line(47, v, 57, v, pin);
        }
        rrect(17, 17, 30, 30, 5, stroke(base, 4));
        rrect(25, 25, 14, 14, 3, fill());

      case .package:
        final p = stroke();
        poly(
          const [
            Offset(32, 6),
            Offset(56, 19),
            Offset(56, 45),
            Offset(32, 58),
            Offset(8, 45),
            Offset(8, 19),
          ],
          p,
          close: true,
        );
        poly(const [Offset(8, 19), Offset(32, 32), Offset(56, 19)], p);
        line(32, 32, 32, 58, p);
        poly(
          const [
            Offset(20, 13),
            Offset(44, 26),
            Offset(44, 37),
            Offset(36, 41),
            Offset(36, 30),
            Offset(12, 17),
          ],
          fill(),
          close: true,
        );
        line(15, 40, 24, 45, stroke(const Color(0xFFFF5733)));

      case .screen:
        final p = stroke(base, 4);
        rrect(6, 10, 52, 36, 5, p);
        line(32, 46, 32, 56, p);
        line(20, 56, 44, 56, p);
        final inner = stroke(const Color(0xFF00BFA5));
        poly(const [Offset(15, 26), Offset(15, 19), Offset(24, 19)], inner);
        poly(const [Offset(49, 30), Offset(49, 37), Offset(40, 37)], inner);
        line(17, 35, 46, 21, inner);

      case .preferences:
        final p = stroke(base, 4);
        line(9, 14, 55, 14, p);
        line(9, 32, 55, 32, p);
        line(9, 50, 55, 50, p);
        canvas.drawCircle(const Offset(23, 14), 7, fill());
        canvas.drawCircle(
          const Offset(42, 32),
          7,
          fill(const Color(0xFF9C36FF)),
        );
        canvas.drawCircle(const Offset(27, 50), 7, fill());

      case .code:
        final p = stroke(base, 5);
        poly(const [Offset(20, 17), Offset(6, 32), Offset(20, 47)], p);
        poly(const [Offset(44, 17), Offset(58, 32), Offset(44, 47)], p);
        line(38, 9, 26, 55, stroke(const Color(0xFF00B8D9), 5));

      case .touch:
        final p = stroke();
        final ripple = Path()
          ..moveTo(13, 26)
          ..arcToPoint(
            const Offset(43, 26),
            radius: const Radius.circular(16),
            largeArc: true,
          );
        canvas.drawPath(ripple, p);
        final ray = stroke(const Color(0xFFFF9100));
        line(8, 12, 5, 9, ray);
        line(28, 8, 28, 5, ray);
        line(48, 12, 51, 9, ray);
        final hand = Path()
          ..moveTo(24, 38)
          ..lineTo(24, 22)
          ..arcToPoint(const Offset(32, 22), radius: const Radius.circular(4))
          ..lineTo(32, 35)
          ..lineTo(36, 31)
          ..arcToPoint(const Offset(42, 31), radius: const Radius.circular(4))
          ..lineTo(51, 40)
          ..lineTo(51, 46)
          ..cubicTo(51, 53, 46, 58, 39, 58)
          ..lineTo(32, 58)
          ..cubicTo(28, 58, 25, 56, 23, 53)
          ..lineTo(14, 39)
          ..arcToPoint(const Offset(20, 34), radius: const Radius.circular(4))
          ..close();
        canvas.drawPath(hand, p);
        line(32, 50, 44, 50, stroke(base, 4));

      case .visual:
        final eye = Path()
          ..moveTo(5, 33)
          ..cubicTo(17, 12, 47, 12, 59, 33)
          ..cubicTo(47, 54, 17, 54, 5, 33)
          ..close();
        canvas.drawPath(eye, stroke(base, 4));
        canvas.drawCircle(const Offset(32, 33), 10, stroke());
        canvas.drawCircle(const Offset(32, 33), 4, fill());
        final star = stroke(const Color(0xFFFFAB00));
        line(49, 6, 49, 16, star);
        line(44, 11, 54, 11, star);

      case .inspector:
        final p = stroke();
        line(25, 17, 38, 17, p);
        line(17, 25, 17, 38, p);
        rrect(7, 7, 18, 18, 4, fill());
        poly(const [Offset(39, 8), Offset(53, 8), Offset(53, 22)], p);
        poly(const [Offset(8, 39), Offset(8, 53), Offset(22, 53)], p);
        canvas.drawCircle(
          const Offset(39, 39),
          12,
          stroke(const Color(0xFF00B8D9), 4),
        );
        line(48, 48, 57, 57, stroke(const Color(0xFF00B8D9), 5));
        rrect(35, 35, 8, 8, 2, fill());

      case .demo:
        poly(
          const [
            Offset(29, 8),
            Offset(36, 23),
            Offset(51, 30),
            Offset(36, 37),
            Offset(29, 54),
            Offset(22, 37),
            Offset(6, 30),
            Offset(22, 23),
          ],
          fill(),
          close: true,
        );
        final sparkle = stroke(const Color(0xFFFFAB00), 4);
        line(51, 5, 51, 17, sparkle);
        line(45, 11, 57, 11, sparkle);
        line(49, 46, 49, 56, sparkle);
        line(44, 51, 54, 51, sparkle);
    }

    canvas.restore();
  }
}

class PluginIconGlyph extends StatelessWidget {
  const PluginIconGlyph(this.icon, {super.key, this.size = 40});
  final PluginIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _PluginIconPainter(icon),
    ),
  );
}

class _PluginIconPainter extends CustomPainter {
  const _PluginIconPainter(this.icon);
  final PluginIcon icon;

  @override
  void paint(Canvas canvas, Size size) => icon.paint(canvas, size);

  @override
  bool shouldRepaint(_PluginIconPainter oldDelegate) =>
      oldDelegate.icon != icon;
}

typedef PluginIconKey = ({PluginIcon icon, double size, double scale});

class PluginIconImage extends ImageProvider<PluginIconKey> {
  const PluginIconImage(this.icon);
  final PluginIcon icon;

  @override
  Future<PluginIconKey> obtainKey(ImageConfiguration configuration) {
    final rawSize = configuration.size?.longestSide;
    final size = rawSize != null && rawSize.isFinite && rawSize > 0
        ? rawSize
        : 64.0;
    final rawScale = configuration.devicePixelRatio;
    final scale = rawScale != null && rawScale.isFinite && rawScale > 0
        ? rawScale
        : 1.0;
    return SynchronousFuture((icon: icon, size: size, scale: scale));
  }

  @override
  ImageStreamCompleter loadImage(
    PluginIconKey key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_load(key));

  Future<ImageInfo> _load(PluginIconKey key) async {
    final pixels = math.max(1, (key.size * key.scale).ceil());
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    key.icon.paint(canvas, Size.square(pixels.toDouble()));
    final picture = recorder.endRecording();
    try {
      return ImageInfo(
        image: await picture.toImage(pixels, pixels),
        scale: key.scale,
      );
    } finally {
      picture.dispose();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is PluginIconImage && other.icon == icon;

  @override
  int get hashCode => icon.hashCode;
}
