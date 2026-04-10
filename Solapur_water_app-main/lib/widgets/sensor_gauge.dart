import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class SensorGauge extends StatelessWidget {
  final String title;
  final double value;
  final double max;
  final String unit;
  final Color? color;

  const SensorGauge({
    super.key,
    required this.title,
    required this.value,
    required this.max,
    required this.unit,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    double percentage = (value / max).clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(
                value: percentage,
                strokeWidth: 10,
                backgroundColor: AppColors.surfaceDark.withOpacity(0.5),
                valueColor: AlwaysStoppedAnimation<Color>(activeColor),
              ),
            ),
            Column(
              children: [
                Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryDark,
                  ),
                ),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryDark,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimaryDark,
          ),
        ),
      ],
    );
  }
}
