import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../services/device_service.dart';
import '../services/sensor_stream_service.dart';
import '../models/device_model.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/glowing_button.dart';

// ─────────────────────────────────────────────────────────
// Main screen: Shows hardware list from DeviceService
// ─────────────────────────────────────────────────────────
class SensorMonitoringScreen extends StatelessWidget {
  const SensorMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;
    final isAdmin = Provider.of<AuthService>(context).isAdmin;
    final deviceService = Provider.of<DeviceService>(context);
    final devices = deviceService.devices;

    final activeCount = devices.where((d) => d.status == DeviceStatus.active).length;
    final alertCount = devices.where((d) => d.status == DeviceStatus.lowPressure).length;
    final offlineCount = devices.where((d) => d.status == DeviceStatus.inactive).length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('REAL-TIME MONITORING'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // ─── Fleet summary bar ───
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                _fleetStat('Active', activeCount, AppColors.accentGreen, isDark),
                const SizedBox(width: 10),
                _fleetStat('Alerts', alertCount, Colors.orange, isDark),
                const SizedBox(width: 10),
                _fleetStat('Offline', offlineCount, AppColors.alertRed, isDark),
                const SizedBox(width: 10),
                _fleetStat('Total', devices.length, accentColor, isDark),
              ],
            ),
          ),

          // ─── Section label ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('HARDWARE NODES',
                    style: TextStyle(
                        color: accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2)),
                Row(
                  children: [
                    Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: accentColor, blurRadius: 4)])),
                    const SizedBox(width: 6),
                    Text('LIVE · 5s',
                        style: TextStyle(color: accentColor.withOpacity(0.7), fontSize: 9)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ─── Device list ───
          Expanded(
            child: devices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sensors_off, size: 56, color: accentColor.withOpacity(0.3)),
                        const SizedBox(height: 12),
                        const Text('No Hardware Registered',
                            style: TextStyle(color: Colors.white38, fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text('Add devices via IoT Device Manager',
                            style: TextStyle(color: Colors.white24, fontSize: 11)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: devices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final device = devices[idx];
                      return _DeviceListCard(
                        device: device,
                        isAdmin: isAdmin,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DeviceDetailScreen(device: device),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.pushNamed(context, '/iot_devices'),
              backgroundColor: accentColor,
              foregroundColor: isDark ? Colors.black : Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add Device', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _fleetStat(String label, int value, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(value.toString(),
                style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(
                    color: isDark ? Colors.white54 : Colors.black54,
                    fontSize: 9,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Device list card widget
// ─────────────────────────────────────────────────────────
class _DeviceListCard extends StatelessWidget {
  final DeviceModel device;
  final bool isAdmin;
  final bool isDark;
  final Color accentColor;
  final VoidCallback onTap;

  const _DeviceListCard({
    required this.device,
    required this.isAdmin,
    required this.isDark,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    Color leftBorder;
    IconData statusIcon;
    switch (device.status) {
      case DeviceStatus.active:
        statusColor = AppColors.accentGreen;
        leftBorder = AppColors.accentGreen;
        statusIcon = Icons.check_circle;
        break;
      case DeviceStatus.lowPressure:
        statusColor = Colors.orange;
        leftBorder = Colors.orange;
        statusIcon = Icons.warning_amber_rounded;
        break;
      case DeviceStatus.inactive:
        statusColor = AppColors.alertRed;
        leftBorder = Colors.grey.shade700;
        statusIcon = Icons.error_outline;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: device.status == DeviceStatus.inactive ? 0.65 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0f2323).withOpacity(0.7) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border(left: BorderSide(color: leftBorder, width: 4)),
            boxShadow: [BoxShadow(color: leftBorder.withOpacity(0.08), blurRadius: 8)],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Device type icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: leftBorder.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  device.type == DeviceType.valveController
                      ? Icons.settings_input_component
                      : Icons.speed,
                  color: leftBorder,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              // ID + Ward
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(device.id,
                        style: TextStyle(
                            color: isDark ? Colors.white : AppColors.textPrimaryLight,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(device.ward,
                        style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text(device.typeLabel,
                        style: TextStyle(
                            color: accentColor.withOpacity(0.7),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1)),
                  ],
                ),
              ),
              // Pressure + status
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 12),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(device.statusLabel,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: statusColor, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('${device.pressure.toStringAsFixed(1)} PSI',
                          style: TextStyle(
                              color: isDark ? Colors.white : AppColors.textPrimaryLight,
                              fontSize: 15,
                              fontWeight: FontWeight.bold)),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('${device.flowRate.toStringAsFixed(0)} L/min',
                          style: const TextStyle(color: Colors.white38, fontSize: 10)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: accentColor.withOpacity(0.5), size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Detail screen: Per-device live monitoring + controls
// ─────────────────────────────────────────────────────────
class DeviceDetailScreen extends StatefulWidget {
  final DeviceModel device;
  const DeviceDetailScreen({super.key, required this.device});

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  final List<FlSpot> _pressureHistory = [];
  final List<FlSpot> _flowHistory = [];
  double _timeX = 0;
  bool _normalizing = false;
  String? _valveMode; // 'OPEN' | 'CLOSE' | 'AUTO'

  @override
  void initState() {
    super.initState();
    // Pre-fill chart with some data
    for (int i = 0; i < 10; i++) {
      _pressureHistory.add(FlSpot(i.toDouble(), widget.device.pressure + (i % 3 - 1) * 2));
      _flowHistory.add(FlSpot(i.toDouble(), widget.device.flowRate + (i % 2) * 3));
    }
    _timeX = 10;
  }

  void _onNewData(double pressure, double flow) {
    setState(() {
      _timeX++;
      _pressureHistory.add(FlSpot(_timeX, pressure));
      _flowHistory.add(FlSpot(_timeX, flow));
      if (_pressureHistory.length > 20) _pressureHistory.removeAt(0);
      if (_flowHistory.length > 20) _flowHistory.removeAt(0);
    });
  }

  Future<void> _normalizePressure() async {
    setState(() => _normalizing = true);
    await Provider.of<DeviceService>(context, listen: false)
        .normalizePressure(widget.device.id);
    if (mounted) {
      setState(() => _normalizing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.accentGreen,
          content: Text('✅ Pressure normalized for ${widget.device.ward}'),
        ),
      );
    }
  }

  void _setValveMode(String mode) {
    setState(() => _valveMode = mode);
    Provider.of<DeviceService>(context, listen: false)
        .toggleValve(widget.device.id, mode);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('Valve ${widget.device.id} set to $mode'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;
    final isAdmin = Provider.of<AuthService>(context).isAdmin;
    final deviceService = Provider.of<DeviceService>(context);

    // Get latest device from service (updated every 5s)
    final device = deviceService.devices.firstWhere(
      (d) => d.id == widget.device.id,
      orElse: () => widget.device,
    );

    // Update chart when data changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onNewData(device.pressure, device.flowRate);
    });

    Color statusColor;
    switch (device.status) {
      case DeviceStatus.active:
        statusColor = AppColors.accentGreen;
        break;
      case DeviceStatus.lowPressure:
        statusColor = Colors.orange;
        break;
      case DeviceStatus.inactive:
        statusColor = AppColors.alertRed;
        break;
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(device.id,
                style: TextStyle(
                    color: accentColor, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(device.ward,
                style: const TextStyle(fontSize: 11, color: Colors.white54)),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: statusColor, blurRadius: 6)])),
              const SizedBox(width: 6),
              Text(device.statusLabel,
                  style: TextStyle(
                      color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
            ]),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── LOW PRESSURE ALERT BANNER ───
          if (device.status == DeviceStatus.lowPressure)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'LOW PRESSURE DETECTED in ${device.ward}. Pressure is ${device.pressure.toStringAsFixed(1)} PSI (threshold: 40 PSI).',
                      style: const TextStyle(color: Colors.orange, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

          // ─── LIVE METRICS GRID ───
          Text('LIVE READINGS',
              style: TextStyle(
                  color: accentColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'PRESSURE',
                  value: '${device.pressure.toStringAsFixed(1)}',
                  unit: 'PSI',
                  color: device.pressure < 40 ? Colors.orange : AppColors.accentGreen,
                  icon: Icons.speed,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  label: 'FLOW RATE',
                  value: '${device.flowRate.toStringAsFixed(1)}',
                  unit: 'L/min',
                  color: accentColor,
                  icon: Icons.water_drop,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          HolographicPanel(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.location_on, color: accentColor, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('LOCATION',
                        style: TextStyle(
                            color: accentColor.withOpacity(0.7),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1)),
                    const SizedBox(height: 2),
                    Text(device.ward,
                        style: TextStyle(
                            color: isDark ? Colors.white : AppColors.textPrimaryLight,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    Text('${device.latitude.toStringAsFixed(4)}, ${device.longitude.toStringAsFixed(4)}',
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 10, fontFamily: 'monospace')),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('TYPE',
                      style: TextStyle(
                          color: accentColor.withOpacity(0.7),
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                  const SizedBox(height: 2),
                  Text(device.typeLabel,
                      style: TextStyle(
                          color: isDark ? Colors.white : AppColors.textPrimaryLight,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ]),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ─── PRESSURE TREND CHART ───
          Text('PRESSURE TREND',
              style: TextStyle(
                  color: accentColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
          const SizedBox(height: 10),
          HolographicPanel(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
            child: SizedBox(
              height: 130,
              child: _pressureHistory.length >= 2
                  ? LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true, drawVerticalLine: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                              getTitlesWidget: (v, _) => Text(
                                v.toStringAsFixed(0),
                                style: const TextStyle(fontSize: 8, color: Colors.white38),
                              ),
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                            show: true, border: Border.all(color: Colors.white10)),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _pressureHistory,
                            isCurved: true,
                            color: statusColor,
                            barWidth: 2.5,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                                show: true, color: statusColor.withOpacity(0.1)),
                          ),
                        ],
                      ),
                    )
                  : Center(
                      child: Text('Collecting data...',
                          style: TextStyle(color: accentColor.withOpacity(0.4)))),
            ),
          ),

          const SizedBox(height: 12),

          // ─── FLOW RATE CHART ───
          Text('FLOW RATE TREND',
              style: TextStyle(
                  color: accentColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
          const SizedBox(height: 10),
          HolographicPanel(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
            child: SizedBox(
              height: 100,
              child: _flowHistory.length >= 2
                  ? LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                              getTitlesWidget: (v, _) => Text(
                                v.toStringAsFixed(0),
                                style: const TextStyle(fontSize: 8, color: Colors.white38),
                              ),
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _flowHistory,
                            isCurved: true,
                            color: accentColor,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                                show: true, color: accentColor.withOpacity(0.08)),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),

          // ─── ADMIN CONTROLS (shown only to admins) ───
          if (isAdmin) ...[
            const SizedBox(height: 24),
            Text('CONTROL PANEL',
                style: TextStyle(
                    color: accentColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2)),
            const SizedBox(height: 10),

            // Pressure Normalize
            HolographicPanel(
              glowColor: AppColors.accentGreen,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.speed, color: AppColors.accentGreen, size: 18),
                    const SizedBox(width: 8),
                    const Text('PRESSURE CONTROL',
                        style: TextStyle(
                            color: AppColors.accentGreen,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5)),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    'Current: ${device.pressure.toStringAsFixed(1)} PSI  |  Target: 45–65 PSI',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  _normalizing
                      ? const Center(child: CircularProgressIndicator())
                      : GlowingButton(
                          text: 'NORMALIZE PRESSURE',
                          isFullWidth: true,
                          icon: Icons.settings_input_component,
                          color: AppColors.accentGreen,
                          onPressed: _normalizePressure,
                        ),
                ],
              ),
            ),

            // Valve controls (only for valve controller devices)
            if (device.type == DeviceType.valveController) ...[
              const SizedBox(height: 12),
              HolographicPanel(
                glowColor: accentColor,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.sync_alt, color: accentColor, size: 18),
                      const SizedBox(width: 8),
                      Text('VALVE CONTROL',
                          style: TextStyle(
                              color: accentColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5)),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: _ValveButton(
                          label: 'OPEN',
                          icon: Icons.lock_open,
                          color: AppColors.accentGreen,
                          isSelected: _valveMode == 'OPEN',
                          onTap: () => _setValveMode('OPEN'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ValveButton(
                          label: 'CLOSE',
                          icon: Icons.lock,
                          color: AppColors.alertRed,
                          isSelected: _valveMode == 'CLOSE',
                          onTap: () => _setValveMode('CLOSE'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ValveButton(
                          label: 'AUTO',
                          icon: Icons.autorenew,
                          color: accentColor,
                          isSelected: _valveMode == 'AUTO' || _valveMode == null,
                          onTap: () => _setValveMode('AUTO'),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text(
                      _valveMode == 'OPEN'
                          ? 'Valve is manually OPEN – water flowing freely.'
                          : _valveMode == 'CLOSE'
                              ? 'Valve is CLOSED – water supply cut off.'
                              : 'Valve in AUTO mode – AI controlled.',
                      style: const TextStyle(color: Colors.white38, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],

            // Pressure sensor doesn't have valve but can still normalize
            if (device.type == DeviceType.pressureSensor) ...[
              const SizedBox(height: 12),
              HolographicPanel(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.info_outline, color: accentColor, size: 16),
                    const SizedBox(width: 8),
                    Text('SENSOR INFO',
                        style: TextStyle(
                            color: accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5)),
                  ]),
                  const SizedBox(height: 8),
                  _infoRow('Device ID', device.id, accentColor),
                  _infoRow('Ward', device.ward, accentColor),
                  _infoRow('Coordinates',
                      '${device.latitude.toStringAsFixed(4)}, ${device.longitude.toStringAsFixed(4)}',
                      accentColor),
                  _infoRow('Last Reading', '${device.pressure.toStringAsFixed(1)} PSI', accentColor),
                  _infoRow('Flow Rate', '${device.flowRate.toStringAsFixed(1)} L/min', accentColor),
                ]),
              ),
            ],
          ],

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Reusable widgets
// ─────────────────────────────────────────────────────────
class _MetricCard extends StatelessWidget {
  final String label, value, unit;
  final Color color;
  final IconData icon;
  final bool isDark;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return HolographicPanel(
      glowColor: color,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.white38, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
            Icon(icon, color: color, size: 16),
          ]),
          const SizedBox(height: 10),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 28, fontWeight: FontWeight.w900)),
          Text(unit,
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }
}

class _ValveButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ValveButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isSelected ? color : Colors.white12,
              width: isSelected ? 1.5 : 1),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12)]
              : [],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
