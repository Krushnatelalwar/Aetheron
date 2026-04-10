import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class HolographicPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final Color? glowColor;

  const HolographicPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.borderRadius = 16.0,
    this.glowColor,
  });


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final actualGlow = glowColor ?? (isDark ? AppColors.primary : AppColors.secondary);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: actualGlow.withOpacity(isDark ? 0.15 : 0.1),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: isDark 
            ? AppColors.surfaceDark.withOpacity(0.9) // More opaque for compatibility
            : AppColors.surfaceLight.withOpacity(0.95),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: actualGlow.withOpacity(isDark ? 0.3 : 0.2),
            width: 1.5,
          ),
        ),
        child: child,
      ),
    );
  }
}
