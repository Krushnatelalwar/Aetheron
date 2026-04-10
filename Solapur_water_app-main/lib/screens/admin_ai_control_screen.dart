import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../services/device_service.dart';
import '../services/sensor_stream_service.dart';
import '../models/device_model.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/glowing_button.dart';

class AdminAIControlScreen extends StatefulWidget {
  const AdminAIControlScreen({super.key});

  @override
  State<AdminAIControlScreen> createState() => _AdminAIControlScreenState();
}

class _AdminAIControlScreenState extends State<AdminAIControlScreen> {
  bool _normalizing = false;
  String? _lastAction;

  Future<void> _normalizeZone(DeviceModel device) async {
    setState(() => _normalizing = true);
    await Provider.of<DeviceService>(context, listen: false).normalizePressure(device.id);
    if (mounted) {
      setState(() {
        _normalizing = false;
        _lastAction = 'Pressure normalized for ${device.ward}';
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: AppColors.accentGreen,
        content: Text('✅ Valve adjusted for ${device.ward}. Pressure normalized to ~45 PSI.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('AI CONTROL CENTER'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.alertRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.alertRed.withOpacity(0.3)),
              ),
              child: const Text('LIVE DETECTION',
                  style: TextStyle(color: AppColors.alertRed, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ),
          ),
        ],
      ),
      body: Consumer2<DeviceService, SensorStreamService>(
        builder: (context, deviceService, sensorService, _) {
          final lowPressureDevices = deviceService.devices
              .where((d) => d.status == DeviceStatus.lowPressure)
              .toList();
          final activeCount = deviceService.devices.where((d) => d.status == DeviceStatus.active).length;
          final inactiveCount = deviceService.devices.where((d) => d.status == DeviceStatus.inactive).length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- SECTION 1: INTELLIGENT VALVE AUTOMATION ---
                Row(
                  children: [
                    Icon(Icons.emergency, color: AppColors.alertRed, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'INTELLIGENT VALVE AUTOMATION',
                      style: TextStyle(
                        color: AppColors.alertRed,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (lowPressureDevices.isEmpty)
                  HolographicPanel(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: AppColors.accentGreen, size: 28),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'All zones operating at optimal pressure. No interventions required.',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : AppColors.textSecondaryLight,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...lowPressureDevices.map((device) => _buildAlertCard(device, isDark)),

                const SizedBox(height: 24),

                // --- SECTION 2: IoT FLEET STATS ---
                Text(
                  'IOT FLEET STATUS',
                  style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildStatCard('Active Nodes', activeCount.toString(), AppColors.accentGreen, Icons.sensors, isDark)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildStatCard('Offline', inactiveCount.toString(), AppColors.alertRed, Icons.sensors_off, isDark)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildStatCard('Total Fleet', deviceService.devices.length.toString(), accentColor, Icons.hub, isDark)),
                  ],
                ),

                const SizedBox(height: 24),

                // --- SECTION 3: CRITICAL LEAK FORECASTS ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppColors.alertRed, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'CRITICAL LEAK FORECASTS',
                          style: TextStyle(
                            color: isDark ? Colors.white : AppColors.textPrimaryLight,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/notifications'),
                      child: Text('VIEW ALL', style: TextStyle(color: accentColor, fontSize: 11)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 210, // Increased from 190 to prevent 4.7px bottom overflow
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildLeakCard('Ward 7 (West End)', 'LK-0922', 85, AppColors.alertRed, isDark),
                      const SizedBox(width: 12),
                      _buildLeakCard('Ward 12 (North)', 'LK-0941', 62, Colors.orange, isDark),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- SECTION 4: WARD INEQUALITY INDEX ---
                Text(
                  'WARD INEQUALITY INDEX',
                  style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
                const SizedBox(height: 12),
                HolographicPanel(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildInequalityRow('#1', 'Ward 5 (Marina)', 0.96, accentColor, isDark, isTop: true),
                      const Divider(height: 16),
                      _buildInequalityRow('#2', 'Ward 1 (Central)', 0.91, Colors.white54, isDark),
                      const Divider(height: 16),
                      _buildInequalityRow('#5', 'Ward 7 (West)', 0.45, AppColors.alertRed, isDark, isCritical: true),
                      const SizedBox(height: 8),
                      Text(
                        'Index calculated from: Pressure uptime, Per-capita supply & Complaint resolution time.',
                        style: TextStyle(
                          color: isDark ? Colors.white24 : Colors.black26,
                          fontSize: 9,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- SECTION 5: AI RECOMMENDATIONS ---
                Row(
                  children: [
                    Icon(Icons.psychology, color: accentColor, size: 20),
                    const SizedBox(width: 8),
                    Text('AI GOVERNANCE RECOMMENDATIONS',
                        style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildAIRecommendation(
                  icon: Icons.bolt,
                  title: 'OPTIMIZE DISTRIBUTION',
                  tag: 'HIGH IMPACT',
                  tagColor: accentColor,
                  body: 'AI suggests increasing pump pressure in Ward 7 by 0.5 bar between 05:00 – 08:00 to mitigate morning supply deficit.',
                  isDark: isDark,
                  accentColor: accentColor,
                  onApprove: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(backgroundColor: AppColors.accentGreen, content: const Text('✅ Action approved and queued.')),
                  ),
                ),
                const SizedBox(height: 12),
                _buildAIRecommendation(
                  icon: Icons.engineering,
                  title: 'PREDICTIVE MAINTENANCE',
                  tag: 'ROUTINE',
                  tagColor: Colors.grey,
                  body: 'Main trunk valve #V-42 shows degradation patterns. Schedule inspection within 72 hours.',
                  isDark: isDark,
                  accentColor: accentColor,
                  onApprove: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(backgroundColor: AppColors.primary, content: const Text('✅ Work order created.')),
                  ),
                ),

                const SizedBox(height: 48),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAlertCard(DeviceModel device, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: HolographicPanel(
        glowColor: AppColors.alertRed,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.alertRed, borderRadius: BorderRadius.circular(4)),
                  child: const Text('Low Pressure', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Text(device.id, style: const TextStyle(color: Colors.white38, fontSize: 11, fontFamily: 'monospace')),
              ],
            ),
            const SizedBox(height: 8),
            Text(device.ward,
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.textPrimaryLight,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                )),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${device.pressure.toStringAsFixed(1)} PSI',
                  style: const TextStyle(color: AppColors.alertRed, fontSize: 32, fontWeight: FontWeight.w900),
                ),
                const SizedBox(width: 8),
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text('Threshold: 40 PSI', style: TextStyle(color: Colors.white38, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _normalizing
                ? const Center(child: CircularProgressIndicator())
                : GlowingButton(
                    text: 'NORMALIZE PRESSURE (~60 PSI)',
                    isFullWidth: true,
                    color: AppColors.accentGreen,
                    icon: Icons.settings_input_component,
                    onPressed: () => _normalizeZone(device),
                  ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'AUTHORIZED ADMIN OVERRIDE ONLY',
                style: TextStyle(color: Colors.white24, fontSize: 9, letterSpacing: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon, bool isDark) {
    return HolographicPanel(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 2),
          Text(
            label, 
            style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 8, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLeakCard(String name, String id, int probability, Color color, bool isDark) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark ? [const Color(0xFF1e293b), const Color(0xFF0f172a)] : [Colors.white, Colors.grey.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                  child: Text(probability >= 80 ? 'HIGH PROBABILITY' : 'MONITORING',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ),
              const SizedBox(width: 4),
              Text(id, style: const TextStyle(color: Colors.white38, fontSize: 9, fontFamily: 'monospace')),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(name, style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 15, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 4),
          Text('Acoustic sensors detected $probability% probability of pipe fracture.',
              style: const TextStyle(color: Colors.white54, fontSize: 10), maxLines: 2, overflow: TextOverflow.ellipsis),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: probability / 100,
                    backgroundColor: Colors.white10,
                    color: color,
                    minHeight: 6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('$probability%', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {},
              child: Text(probability >= 80 ? 'DISPATCH TEAM' : 'VERIFY STATUS',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInequalityRow(String rank, String ward, double score, Color color, bool isDark,
      {bool isTop = false, bool isCritical = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: isCritical
          ? BoxDecoration(
              color: AppColors.alertRed.withOpacity(0.05),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.alertRed.withOpacity(0.2)),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Text(rank, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    ward, 
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(score.toString(), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildAIRecommendation({
    required IconData icon,
    required String title,
    required String tag,
    required Color tagColor,
    required String body,
    required bool isDark,
    required Color accentColor,
    required VoidCallback onApprove,
  }) {
    return HolographicPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: accentColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 11, fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: tagColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(tag, style: TextStyle(color: tagColor, fontSize: 8, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(body, style: TextStyle(color: isDark ? Colors.white60 : AppColors.textSecondaryLight, fontSize: 11)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GlowingButton(
                        text: 'APPROVE',
                        onPressed: onApprove,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: isDark ? Colors.white24 : Colors.black26),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('DETAILS', style: TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
