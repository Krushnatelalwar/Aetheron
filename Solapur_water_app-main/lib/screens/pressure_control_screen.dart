import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/glowing_button.dart';

class PressureControlScreen extends StatefulWidget {
  const PressureControlScreen({super.key});

  @override
  State<PressureControlScreen> createState() => _PressureControlScreenState();
}

class _PressureControlScreenState extends State<PressureControlScreen> {
  final List<Map<String, dynamic>> _zones = [
    {'name': 'Ward 08 Central', 'pressure': 22.5, 'status': 'CRITICAL', 'critical': true},
    {'name': 'Ward 12 Industrial', 'pressure': 18.0, 'status': 'CRITICAL', 'critical': true},
    {'name': 'Ward 04 Residential', 'pressure': 45.0, 'status': 'OPTIMAL', 'critical': false},
    {'name': 'DMA South 01', 'pressure': 28.5, 'status': 'LOW', 'critical': false},
  ];

  void _normalizeZone(int index) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Simulate flow redirect logic
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      Navigator.pop(context); // Close loader
      setState(() {
        _zones[index]['pressure'] = 42.0;
        _zones[index]['status'] = 'OPTIMAL';
        _zones[index]['critical'] = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.accentGreen,
          content: Text('Gate valves adjusted for ${_zones[index]['name']}. Pressure normalized.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('VALVE CONTROL CENTER'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NETWORK PRESSURE LEGEND',
              style: TextStyle(
                color: accentColor, 
                fontSize: 11, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            ..._zones.asMap().entries.map((entry) {
              final idx = entry.key;
              final zone = entry.value;
              return _buildZoneCard(idx, zone, isDark);
            }),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildZoneCard(int index, Map<String, dynamic> zone, bool isDark) {
    final isCritical = zone['critical'] as bool;
    final color = isCritical ? AppColors.alertRed : (zone['status'] == 'LOW' ? Colors.orange : AppColors.accentGreen);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: HolographicPanel(
        glowColor: color,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(zone['name'] as String, 
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                        fontWeight: FontWeight.bold, 
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Current Pressure: ${zone['pressure']} PSI', 
                      style: TextStyle(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    zone['status'] as String,
                    style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            if (isCritical) ...[
              Divider(color: isDark ? Colors.white10 : Colors.black12, height: 24),
              GlowingButton(
                text: 'NORMALIZE ZONE',
                isFullWidth: true,
                color: AppColors.accentGreen,
                icon: Icons.power_settings_new,
                onPressed: () => _normalizeZone(index),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
