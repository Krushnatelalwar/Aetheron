import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/animated_chart.dart';

class RainfallMonitoringScreen extends StatelessWidget {
  const RainfallMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('HYDRO-METEOROLOGY'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PRECIPITATION ANALYTICS',
              style: TextStyle(
                color: accentColor, 
                fontSize: 11, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),

            // Heatmap Placeholder
            HolographicPanel(
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.map, color: accentColor, size: 20),
                      const SizedBox(width: 8),
                      Text('RAINFALL HEATMAP (SOLAPUR DISTRICT)', 
                        style: TextStyle(
                          color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Icon(Icons.blur_on_outlined, 
                            size: 100, 
                            color: accentColor.withOpacity(0.2),
                          ),
                        ),
                        _buildRainDot(50, 40, Colors.blue),
                        _buildRainDot(120, 100, Colors.lightBlue),
                        _buildRainDot(180, 150, Colors.cyan),
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Text('LIVE SENSOR FEED', 
                            style: TextStyle(
                              color: accentColor, 
                              fontSize: 8, 
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Reservoir Levels
            Text(
              'RESERVOIR REFILL DATA',
              style: TextStyle(
                color: accentColor, 
                fontSize: 11, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            HolographicPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('UJJANI DAM INFLOW TREND', 
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SizedBox(
                    height: 150,
                    child: AnimatedChart(
                      spots: [
                        FlSpot(1, 25),
                        FlSpot(2, 30),
                        FlSpot(3, 45),
                        FlSpot(4, 80),
                        FlSpot(5, 75),
                        FlSpot(6, 90),
                      ],
                      color: AppColors.primary,
                      minY: 0,
                      maxY: 100,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildStatRow('Current Capacity', '82.4 TMC', accentColor, isDark),
                  const SizedBox(height: 8),
                  _buildStatRow('Fill Rate %', '+1.20 / day', AppColors.accentGreen, isDark),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildRainDot(double x, double y, Color color) {
    return Positioned(
      left: x,
      top: y,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withOpacity(0.6), Colors.transparent],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, 
          style: TextStyle(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
            fontSize: 12,
          ),
        ),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}
