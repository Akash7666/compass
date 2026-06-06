import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../../core/config/theme/colors.dart';
import '../../../../core/utils/angle_utils.dart';
import '../../../widgets/common/animated_gradient_border.dart';
import '../../../widgets/common/glowing_circle.dart';
import 'direction_arrow.dart';

/// The full circular compass: an animated gradient ring, a rotating dial of
/// ticks + cardinal labels, a fixed north reference, the centre read-out and a
/// glowing destination arrow.
///
/// Rotation is driven by a per-frame angular lerp ([_SmoothAngle]) so motion is
/// fluid and wrap-around safe (359°→1° travels +2°, never −358°).
class CompassWidget extends StatelessWidget {
  final double heading; // true-north device heading
  final double? relativeDirection; // on-screen arrow angle, null if no target
  final bool onTarget;
  final double size;

  const CompassWidget({
    super.key,
    required this.heading,
    required this.relativeDirection,
    required this.onTarget,
    this.size = 320,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          GlowingCircle(
            size: size * 1.15,
            color: onTarget ? AppColors.glowCyan : AppColors.glowBlue,
            intensity: 0.18,
          ),
          AnimatedGradientBorder(
            size: size,
            thickness: 2.5,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Rotating dial: counter-rotates against the heading so that
                // the painted N always points to true geographic north.
                _SmoothAngle(
                  target: -heading,
                  builder: (_, angle) => Transform.rotate(
                    angle: angle,
                    child: CustomPaint(
                      size: Size.square(size),
                      painter: _DialPainter(),
                    ),
                  ),
                ),
                // Centre digital read-out.
                _CenterReadout(heading: heading),
                // Destination arrow (only when a target is set).
                if (relativeDirection != null)
                  _SmoothAngle(
                    target: AngleUtils.toRadians(relativeDirection!),
                    builder: (_, angle) => Transform.rotate(
                      angle: angle,
                      child: CustomPaint(
                        size: Size(size * 0.5, size * 0.78),
                        painter: DirectionArrowPainter(onTarget: onTarget),
                      ),
                    ),
                  ),
                // Fixed top reference marker (the "you are facing" index).
                Positioned(
                  top: 6,
                  child: Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.northRed,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.northRed.withOpacity(0.8),
                          blurRadius: 8,
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Drives a frame-by-frame shortest-arc lerp toward [target] (radians).
class _SmoothAngle extends StatefulWidget {
  final double target;
  final Widget Function(BuildContext, double angle) builder;
  const _SmoothAngle({required this.target, required this.builder});

  @override
  State<_SmoothAngle> createState() => _SmoothAngleState();
}

class _SmoothAngleState extends State<_SmoothAngle>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _current = 0;

  @override
  void initState() {
    super.initState();
    _current = widget.target;
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration _) {
    // Critically-damped follow: move a fraction of the shortest delta each
    // frame -> spring-like ease-out with no overshoot, ~stable at 60/120fps.
    final deltaDeg = AngleUtils.shortestDelta(
      AngleUtils.toDegrees(_current),
      AngleUtils.toDegrees(widget.target),
    );
    if (deltaDeg.abs() < 0.05) return;
    final next = _current + AngleUtils.toRadians(deltaDeg) * 0.18;
    setState(() => _current = next);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _current);
}

/// Paints the tick marks, degree minor/major ticks and N/E/S/W labels.
class _DialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (int deg = 0; deg < 360; deg += 5) {
      final isMajor = deg % 45 == 0;
      final isMid = deg % 15 == 0;
      final angle = AngleUtils.toRadians(deg.toDouble()) - math.pi / 2;
      final outer = radius - 10;
      final len = isMajor ? 18.0 : (isMid ? 12.0 : 6.0);
      final p1 = center +
          Offset(math.cos(angle) * outer, math.sin(angle) * outer);
      final p2 = center +
          Offset(math.cos(angle) * (outer - len),
              math.sin(angle) * (outer - len));
      final paint = Paint()
        ..color = isMajor
            ? AppColors.glowCyan.withOpacity(0.9)
            : AppColors.textTertiary.withOpacity(isMid ? 0.7 : 0.4)
        ..strokeWidth = isMajor ? 2.4 : 1.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, paint);
    }

    // Cardinal labels.
    const cardinals = {0: 'N', 90: 'E', 180: 'S', 270: 'W'};
    cardinals.forEach((deg, label) {
      final angle = AngleUtils.toRadians(deg.toDouble()) - math.pi / 2;
      final r = radius - 44;
      final pos =
          center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: deg == 0 ? AppColors.northRed : AppColors.textPrimary,
            fontSize: deg == 0 ? 22 : 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Centre numeric heading + cardinal read-out.
class _CenterReadout extends StatelessWidget {
  final double heading;
  const _CenterReadout({required this.heading});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${heading.round()}°',
          style: const TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          AngleUtils.cardinal16(heading),
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.glowCyan,
            fontWeight: FontWeight.w600,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }
}
