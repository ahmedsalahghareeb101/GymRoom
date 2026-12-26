import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Advanced, high-craft athletic background (60fps pure vector CustomPainter).
/// Features a deep midnight-carbon diagonal base, flowing topographic wave
/// contours, and subtle architectural light beams — inspired by Whoop / Nike Pro.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0E1624), // Deep steel-midnight
            Color(0xFF090D14), // Carbon core
            Color(0xFF05070B), // Pure obsidian base
          ],
          stops: [0.0, 0.5, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _AdvancedAthleticPainter(),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AdvancedAthleticPainter extends CustomPainter {
  const _AdvancedAthleticPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Diagonal architectural light sweep (subtle top-right beam)
    final beamPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF00D4FF).withValues(alpha: 0.10),
          const Color(0xFF38BDF8).withValues(alpha: 0.045),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.65));

    final beamPath = Path()
      ..moveTo(w * 0.35, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.52)
      ..lineTo(w * 0.08, h * 0.28)
      ..close();
    canvas.drawPath(beamPath, beamPaint);

    // 2. Precision concentric athletic arcs (top-right origin)
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final arcCenter = Offset(w * 1.05, -h * 0.04);
    for (int i = 1; i <= 5; i++) {
      arcPaint.color = const Color(0xFF00D4FF)
          .withValues(alpha: (0.095 - (i * 0.015)).clamp(0.015, 0.095));
      canvas.drawCircle(arcCenter, w * 0.19 * i, arcPaint);
    }

    // 3. Flowing topographic contour wave lines (lower half depth)
    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    const lineCount = 9;
    for (int i = 0; i < lineCount; i++) {
      final t = i / (lineCount - 1);
      final baseY = h * (0.46 + (t * 0.56));
      final amplitude = 18.0 + (t * 16.0);
      final freq = 1.8 + (t * 0.5);
      final phase = i * 0.55;

      wavePaint.color = Color.lerp(
        const Color(0xFF38BDF8),
        const Color(0xFF00D4FF),
        t,
      )!
          .withValues(alpha: 0.035 + (math.sin(t * math.pi) * 0.04));

      final path = Path();
      const steps = 36;
      for (int s = 0; s <= steps; s++) {
        final px = (w / steps) * s;
        final nx = s / steps;
        final py = baseY +
            math.sin((nx * math.pi * freq) + phase) * amplitude +
            math.cos((nx * math.pi * 1.2) - phase * 0.7) * (amplitude * 0.35);
        if (s == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      canvas.drawPath(path, wavePaint);
    }

    // 4. Subtle vignette along bottom edge so cards & nav pop cleanly
    final vignettePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.35),
        ],
        begin: Alignment.center,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, h * 0.65, w, h * 0.35));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.65, w, h * 0.35), vignettePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
