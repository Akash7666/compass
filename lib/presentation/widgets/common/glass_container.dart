import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/config/theme/colors.dart';

/// Reusable frosted-glass surface (BackdropFilter + translucent gradient).
class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color? tint;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.blur = 18,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (tint ?? Colors.white).withOpacity(0.10),
                (tint ?? Colors.white).withOpacity(0.03),
              ],
            ),
            border: Border.all(color: AppColors.cardBorder, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
