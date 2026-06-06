import 'package:flutter/material.dart';
import '../../../core/config/theme/colors.dart';

/// A soft radial glow disc used behind the compass and the destination arrow.
class GlowingCircle extends StatelessWidget {
  final double size;
  final Color color;
  final double intensity;
  const GlowingCircle({
    super.key,
    required this.size,
    this.color = AppColors.glowBlue,
    this.intensity = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(intensity),
              color.withOpacity(0),
            ],
          ),
        ),
      ),
    );
  }
}
