import 'dart:math';
import 'package:flutter/material.dart';

class Bubble {
  double x, y, radius, dx, dy;

  Bubble({
    required this.x,
    required this.y,
    required this.radius,
    required this.dx,
    required this.dy,
  });
}

class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;

  BubblePainter(this.bubbles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    for (var bubble in bubbles) {
      paint.color = Colors.white.withOpacity(0.08 + Random().nextDouble() * 0.3);
      canvas.drawCircle(
        Offset(bubble.x * size.width, bubble.y * size.height),
        bubble.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
