import 'package:flutter/material.dart';
import '../../../core/config/theme/colors.dart';

/// A slowly rotating conic-gradient ring used to frame the compass for a
/// premium "energised" look. Pure GPU transform — cheap to animate at 60fps.
class AnimatedGradientBorder extends StatefulWidget {
  final double size;
  final double thickness;
  final Widget child;
  const AnimatedGradientBorder({
    super.key,
    required this.size,
    required this.child,
    this.thickness = 3,
  });

  @override
  State<AnimatedGradientBorder> createState() => _AnimatedGradientBorderState();
}

class _AnimatedGradientBorderState extends State<AnimatedGradientBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Transform.rotate(
              angle: _c.value * 6.28318,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      AppColors.glowCyan,
                      AppColors.glowBlue,
                      AppColors.glowViolet,
                      AppColors.glowBlue,
                      AppColors.glowCyan,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: widget.size - widget.thickness * 2,
            height: widget.size - widget.thickness * 2,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.compassBg,
            ),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
