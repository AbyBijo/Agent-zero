import 'package:flutter/material.dart';

import 'avatars_data.dart';

export 'avatars_data.dart';

/// Origami avatar rendered from generated polygon data
/// (avatars/make_avatars.py is the source of truth). Vector-drawn
/// in a fixed circular slot: the widget is exactly [size] square at
/// any text scale, so it can never push surrounding layout around.
class AvatarView extends StatelessWidget {
  final String avatarId;
  final double size;
  final bool selected;

  const AvatarView({
    super.key,
    required this.avatarId,
    this.size = 56,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final def = avatarById(avatarId);
    return Semantics(
      label: '${def.name} avatar',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _AvatarPainter(def, selected: selected),
          size: Size(size, size),
        ),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  final AvatarDef def;
  final bool selected;

  const _AvatarPainter(this.def, {required this.selected});

  static const Color _bg = Color(0xFF101010);
  static const Color _ring = Color(0xFF2E2E2E);
  static const Color _selectedRing = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawCircle(center, radius, Paint()..color = _bg);
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.scale(scale);

    for (final shape in def.shapes) {
      switch (shape.kind) {
        case AvatarShapeKind.poly:
          final path = Path();
          final pts = shape.points;
          if (pts.length >= 6) {
            path.moveTo(pts[0], pts[1]);
            for (var i = 2; i + 1 < pts.length; i += 2) {
              path.lineTo(pts[i], pts[i + 1]);
            }
            path.close();
            canvas.drawPath(path, Paint()..color = shape.fill);
          }
        case AvatarShapeKind.circle:
          canvas.drawCircle(
            Offset(shape.points[0], shape.points[1]),
            shape.radius,
            Paint()..color = shape.fill,
          );
        case AvatarShapeKind.line:
          final pts = shape.points;
          final path = Path();
          if (pts.length >= 4) {
            path.moveTo(pts[0], pts[1]);
            for (var i = 2; i + 1 < pts.length; i += 2) {
              path.lineTo(pts[i], pts[i + 1]);
            }
            canvas.drawPath(
              path,
              Paint()
                ..color = shape.fill
                ..style = PaintingStyle.stroke
                ..strokeWidth = shape.strokeWidth
                ..strokeCap = StrokeCap.round
                ..strokeJoin = StrokeJoin.round,
            );
          }
      }
    }
    canvas.restore();

    canvas.drawCircle(
      center,
      radius - (selected ? 1.4 : 0.7),
      Paint()
        ..color = selected ? _selectedRing : _ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 2.8 : 1.4,
    );
  }

  @override
  bool shouldRepaint(_AvatarPainter old) =>
      old.def.id != def.id || old.selected != selected;
}
