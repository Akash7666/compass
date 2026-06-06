import 'package:flutter/material.dart';
import '../../../../core/config/theme/colors.dart';

/// Glowing destination arrow painter. Points straight up in its own coordinate
/// space; the parent rotates it to the relative direction.
class DirectionArrowPainter extends CustomPainter {
  final bool onTarget;
  DirectionArrowPainter({required this.onTarget});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final glow = onTarget ? AppColors.glowCyan : AppColors.glowBlue;

    // Arrow shaft + head as a single path.
    final path = Path()
      ..moveTo(cx, h * 0.06) // tip
      ..lineTo(cx + w * 0.13, h * 0.30)
      ..lineTo(cx + w * 0.045, h * 0.30)
      ..lineTo(cx + w * 0.045, h * 0.74)
      ..lineTo(cx - w * 0.045, h * 0.74)
      ..lineTo(cx - w * 0.045, h * 0.30)
      ..lineTo(cx - w * 0.13, h * 0.30)
      ..close();

    final shader = const LinearGradient(
      colors: [AppColors.glowCyan, AppColors.glowBlue],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Outer glow.
    canvas.drawPath(
      path,
      Paint()
        ..color = glow.withOpacity(onTarget ? 0.9 : 0.6)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, onTarget ? 16 : 10),
    );

    // Solid body.
    canvas.drawPath(path, Paint()..shader = shader);

    // Tail counterweight dot.
    canvas.drawCircle(
      Offset(cx, h * 0.80),
      w * 0.04,
      Paint()..color = AppColors.textSecondary.withOpacity(0.8),
    );
  }

  @override
  bool shouldRepaint(covariant DirectionArrowPainter old) =>
      old.onTarget != onTarget;
}
