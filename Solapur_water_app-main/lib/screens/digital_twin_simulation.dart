import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/glowing_button.dart';

class DigitalTwinSimulation extends StatefulWidget {
  const DigitalTwinSimulation({super.key});

  @override
  State<DigitalTwinSimulation> createState() => _DigitalTwinSimulationState();
}

class _DigitalTwinSimulationState extends State<DigitalTwinSimulation> {
  bool _isSimulating = false;
  String _activeSimulation = 'None';
  double _globalPressure = 45.0;

  void _runSimulation(String type) async {
    setState(() {
      _isSimulating = true;
      _activeSimulation = type;
    });

    // Mock simulation logic
    if (type == 'STRESS TEST') {
      for (int i = 0; i < 5; i++) {
        await Future.delayed(const Duration(milliseconds: 500));
        setState(() => _globalPressure += 10);
      }
    } else if (type == 'MOCK BURST') {
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _globalPressure = 5.0);
    }

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isSimulating = false;
        _activeSimulation = 'Complete';
        _globalPressure = 45.0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$type Simulation Complete. No structural anomalies detected.')),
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
        title: const Text('DIGITAL TWIN SIM'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Simulation Visualizer
            HolographicPanel(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.settings_input_component_outlined, color: accentColor, size: 60),
                  const SizedBox(height: 24),
                  Text(
                    _isSimulating ? 'SIMULATION ACTIVE' : 'SYSTEM IDLE',
                    style: TextStyle(
                      color: _isSimulating ? AppColors.alertRed : AppColors.accentGreen,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'MODE: $_activeSimulation',
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Metrics
            Row(
              children: [
                Expanded(child: _buildMetricCard('NETWORK LOAD', '82%', accentColor, isDark)),
                const SizedBox(width: 12),
                Expanded(child: _buildMetricCard('PRED. STRESS', '${_globalPressure.toInt()} PSI', 
                  _globalPressure > 70 ? AppColors.alertRed : (isDark ? Colors.white : AppColors.textPrimaryLight), isDark)),
              ],
            ),
            const SizedBox(height: 32),

            // Simulation Controls
            Align(
              alignment: Alignment.centerLeft,
              child: Text('AVAILABLE SIMULATORS', 
                style: TextStyle(
                  color: accentColor, 
                  fontSize: 11, 
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildSimAction('STRESS TEST (HIGH DEMAND)', 'Verify DMA resilience under max load.', Icons.speed, () => _runSimulation('STRESS TEST'), isDark, accentColor),
            const SizedBox(height: 12),
            _buildSimAction('PIPE BURST SCENARIO', 'Propagate leak alerts through digital twin.', Icons.flash_on, () => _runSimulation('MOCK BURST'), isDark, accentColor),
            const SizedBox(height: 12),
            _buildSimAction('RESERVOIR DEPLETION', 'Analyze supply inequality impact.', Icons.trending_down, () => _runSimulation('DEPLETION'), isDark, accentColor),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, Color color, bool isDark) {
    return HolographicPanel(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(label, 
            style: TextStyle(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildSimAction(String title, String desc, IconData icon, VoidCallback onTap, bool isDark, Color accent) {
    return InkWell(
      onTap: _isSimulating ? null : onTap,
      child: HolographicPanel(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: accent),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(title, 
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 13,
                    ),
                  ),
                  Text(desc, 
                    style: TextStyle(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (!_isSimulating) Icon(Icons.play_arrow, color: accent, size: 20),
          ],
        ),
      ),
    );
  }
}
