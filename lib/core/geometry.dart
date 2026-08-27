import 'dart:math';

import 'package:flutter/material.dart';

bool pointInTriangle(Offset p, Offset a, Offset b, Offset c) {
  double sign(Offset p1, Offset p2, Offset p3) {
    return (p1.dx - p3.dx) * (p2.dy - p3.dy) - (p2.dx - p3.dx) * (p1.dy - p3.dy);
  }

  final b1 = sign(p, a, b) < 0;
  final b2 = sign(p, b, c) < 0;
  final b3 = sign(p, c, a) < 0;
  return (b1 == b2) && (b2 == b3);
}

double triangleArea(Offset a, Offset b, Offset c) {
  return (a.dx * (b.dy - c.dy) + b.dx * (c.dy - a.dy) + c.dx * (a.dy - b.dy)).abs() / 2;
}

double dist(Offset a, Offset b) => (a - b).distance;

class DashedPathPainter extends CustomPainter {
  DashedPathPainter({
    required this.points,
    required this.color,
    this.fill,
    this.stroke = 3,
  });

  final List<Offset> points;
  final Color color;
  final Color? fill;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    if (points.length >= 3) {
      path.close();
      if (fill != null) {
        canvas.drawPath(path, Paint()..color = fill!);
      }
    }
    final dash = _dash(path, 14, 10);
    canvas.drawPath(
      dash,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    if (points.length >= 3) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 0.55,
      );
    }
  }

  Path _dash(Path source, double dash, double gap) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      var d = 0.0;
      var draw = true;
      while (d < metric.length) {
        final len = draw ? dash : gap;
        final next = min(metric.length, d + len);
        if (draw) {
          out.addPath(metric.extractPath(d, next), Offset.zero);
        }
        d = next;
        draw = !draw;
      }
    }
    return out;
  }

  @override
  bool shouldRepaint(covariant DashedPathPainter old) =>
      old.points != points || old.color != color || old.fill != fill;
}
