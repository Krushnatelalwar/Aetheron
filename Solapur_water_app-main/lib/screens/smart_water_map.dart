import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../services/device_service.dart';
import '../models/device_model.dart';
import '../widgets/glowing_button.dart';
import '../widgets/holographic_panel.dart';

class SmartWaterMap extends StatefulWidget {
  const SmartWaterMap({super.key});

  @override
  State<SmartWaterMap> createState() => _SmartWaterMapState();
}

class _SmartWaterMapState extends State<SmartWaterMap> {
  final MapController _mapController = MapController();
  bool _showPipelines = true;
  bool _showESR = true;
  bool _showZones = true;
  bool _showPressureLayer = false;
  bool _showDeviceMarkers = true;
  String? _selectedWard;
  double _glowOpacity = 0.5;
  late Timer _timer;
  String _mapLayer = 'Infrastructure';

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (mounted) {
        setState(() {
          _glowOpacity = _glowOpacity == 0.5 ? 1.0 : 0.5;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _onWardTap(String name, String status, Color color) {
    setState(() {
      _selectedWard = name;
    });
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor.withOpacity(0.9),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                  child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Infrastructure Health: 92%'),
            const SizedBox(height: 8),
            const Text('Last Supply: 4h ago'),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: GlowingButton(text: 'DETAILED ANALYTICS', onPressed: () {})),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authService = Provider.of<AuthService>(context);
    final deviceService = Provider.of<DeviceService>(context);
    final isAdmin = authService.isAdmin;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(17.6599, 75.9064),
              initialZoom: 14.5,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.solapur_water_app',
                tileBuilder: (context, tileWidget, tile) {
                  if (!isDark) return tileWidget;
                  return ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      -1.0, 0.0, 0.0, 0.0, 255.0,
                      0.0, -1.0, 0.0, 0.0, 255.0,
                      0.0, 0.0, -1.0, 0.0, 255.0,
                      0.0, 0.0, 0.0, 1.0, 0.0,
                    ]),
                    child: tileWidget,
                  );
                },
              ),

              if (_showZones) ...[
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: const [
                        LatLng(17.65, 75.90), LatLng(17.67, 75.90), LatLng(17.67, 75.92), LatLng(17.65, 75.92),
                      ],
                      color: _showPressureLayer ? Colors.green.withOpacity(0.3) : Colors.blue.withOpacity(0.1),
                      borderStrokeWidth: 2,
                      borderColor: Colors.blueAccent.withOpacity(0.5),
                      isFilled: true,
                    ),
                    Polygon(
                      points: const [
                        LatLng(17.65, 75.89), LatLng(17.66, 75.90), LatLng(17.65, 75.91), LatLng(17.64, 75.90),
                      ],
                      color: _showPressureLayer ? Colors.orange.withOpacity(0.3) : Colors.cyan.withOpacity(0.1),
                      borderStrokeWidth: 2,
                      borderColor: Colors.cyanAccent.withOpacity(0.5),
                      isFilled: true,
                    ),
                  ],
                ),
              ],

              if (_showPipelines) ...[
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: const [LatLng(17.6599, 75.9064), LatLng(17.6650, 75.9150), LatLng(17.6750, 75.9250)],
                      strokeWidth: 4,
                      color: Colors.blueAccent.withOpacity(_glowOpacity),
                    ),
                    Polyline(
                      points: const [LatLng(17.6599, 75.9064), LatLng(17.6550, 75.8950), LatLng(17.6450, 75.8850)],
                      strokeWidth: 4,
                      color: Colors.blueAccent.withOpacity(_glowOpacity),
                    ),
                  ],
                ),
              ],

              if (_showDeviceMarkers)
                MarkerLayer(
                  markers: deviceService.devices.map((device) {
                    Color markerColor;
                    switch (device.status) {
                      case DeviceStatus.active:
                        markerColor = Colors.green;
                        break;
                      case DeviceStatus.lowPressure:
                        markerColor = Colors.amber;
                        break;
                      case DeviceStatus.inactive:
                        markerColor = Colors.red;
                        break;
                    }
                    return Marker(
                      point: LatLng(device.latitude, device.longitude),
                      width: 50,
                      height: 50,
                      child: GestureDetector(
                        onTap: () => _showDevicePopup(context, device, isAdmin, markerColor),
                        child: Column(
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: markerColor,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: markerColor.withOpacity(0.6), blurRadius: 10, spreadRadius: 2)],
                                border: Border.all(color: Colors.white30, width: 1.5),
                              ),
                              child: device.status == DeviceStatus.lowPressure
                                  ? const Icon(Icons.priority_high, size: 10, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(height: 2),
                            Text(device.id,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 4, color: Colors.black)])),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

              if (_showESR)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: const LatLng(17.6650, 75.9150),
                      width: 60, height: 60,
                      child: GestureDetector(
                        onTap: () => _onWardTap("ESR North Solapur", "OPTIMAL", Colors.green),
                        child: _GlowIcon(icon: Icons.water_drop, color: accentColor, label: "ESR-01"),
                      ),
                    ),
                    Marker(
                      point: const LatLng(17.6550, 75.8950),
                      width: 60, height: 60,
                      child: GestureDetector(
                        onTap: () => _onWardTap("Main WTP Solapur", "OPERATIONAL", Colors.blueAccent),
                        child: _GlowIcon(icon: Icons.factory, color: Colors.blueAccent, label: "WTP"),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          
          Positioned(
            top: 48,
            left: 20,
            right: 20,
            child: HolographicPanel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.hub_outlined, color: accentColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isAdmin ? 'ADMIN: LIVE INFRASTRUCTURE MAP' : 'SOLAPUR SMART MAP 3D',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: accentColor, letterSpacing: 1.2)),
                        Text(_selectedWard ?? 'Solapur Smart Water Grid',
                            style: TextStyle(fontSize: 12, color: isDark ? Colors.white : AppColors.textPrimaryLight, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  _buildStatusDot(Colors.green),
                  const SizedBox(width: 8),
                  if (isAdmin)
                    Text('Sync: 5s', style: TextStyle(color: accentColor.withOpacity(0.6), fontSize: 9)),
                ],
              ),
            ),
          ),

          // Layer filter chips (Admin only)
          if (isAdmin)
            Positioned(
              top: 120,
              left: 20,
              right: 20,
              child: Row(
                children: ['Infrastructure', 'Wards', 'Sensors'].map((layer) {
                  final isSelected = _mapLayer == layer;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      onTap: () => setState(() => _mapLayer = layer),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? accentColor : (isDark ? const Color(0xFF0f2323).withOpacity(0.7) : Colors.white.withOpacity(0.7)),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSelected ? accentColor : accentColor.withOpacity(0.3)),
                        ),
                        child: Text(layer,
                            style: TextStyle(
                                color: isSelected ? (isDark ? Colors.black : Colors.white) : accentColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          Positioned(
            right: 20,
            top: 150,
            child: Column(
              children: [
                _buildMapTool(Icons.layers, () => setState(() => _showZones = !_showZones), _showZones, accentColor, isDark),
                const SizedBox(height: 12),
                _buildMapTool(Icons.water_damage, () => setState(() => _showPipelines = !_showPipelines), _showPipelines, accentColor, isDark),
                const SizedBox(height: 12),
                _buildMapTool(Icons.storage, () => setState(() => _showESR = !_showESR), _showESR, accentColor, isDark),
                if (isAdmin) ...[
                  const SizedBox(height: 12),
                  _buildMapTool(Icons.speed, () => setState(() => _showPressureLayer = !_showPressureLayer), _showPressureLayer, Colors.orangeAccent, isDark),
                ],
              ],
            ),
          ),

          Positioned(
            right: 20,
            bottom: 40,
            child: HolographicPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LegendItem(color: Colors.blueAccent, label: 'Main Pipeline', isDark: isDark),
                  const SizedBox(height: 4),
                  _LegendItem(color: Colors.lightBlueAccent, label: 'Active Flow', isDark: isDark),
                  const SizedBox(height: 4),
                  _LegendItem(color: Colors.cyanAccent, label: 'DMA Zone', isDark: isDark),
                ],
              ),
            ),
          ),

          Positioned(
            left: 20,
            bottom: 40,
            child: HolographicPanel(
              child: Text(
                'TAP TO ROTATE / ZOOM',
                style: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDevicePopup(BuildContext context, DeviceModel device, bool isAdmin, Color markerColor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF0f2323).withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: markerColor.withOpacity(0.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ID: ${device.id}',
                              style: TextStyle(color: markerColor, fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'monospace')),
                          Text(device.ward, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: markerColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: markerColor.withOpacity(0.4)),
                        ),
                        child: Text(device.statusLabel.toUpperCase(),
                            style: TextStyle(color: markerColor, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('REAL-TIME PRESSURE', style: TextStyle(color: Colors.white38, fontSize: 8, letterSpacing: 1)),
                            const SizedBox(height: 2),
                            Text('${device.pressure.toStringAsFixed(1)} PSI',
                                style: TextStyle(color: markerColor, fontSize: 22, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('FLOW RATE', style: TextStyle(color: Colors.white38, fontSize: 8, letterSpacing: 1)),
                          const SizedBox(height: 2),
                          Text('${device.flowRate.toStringAsFixed(0)} L/s',
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                  if (isAdmin) ...[
                    const SizedBox(height: 16),
                    GlowingButton(
                      text: 'NORMALIZE PRESSURE',
                      isFullWidth: true,
                      icon: Icons.settings_remote,
                      onPressed: () async {
                        Navigator.pop(context);
                        await Provider.of<DeviceService>(context, listen: false).normalizePressure(device.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.accentGreen,
                              content: Text('✅ Pressure normalized for ${device.ward}'),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Polygon _build3DBlock(LatLng center, Color color, {double height = 0.001}) {
    const double size = 0.001;
    return Polygon(
      points: [
        LatLng(center.latitude - size, center.longitude - size),
        LatLng(center.latitude + size, center.longitude - size),
        LatLng(center.latitude + size + 0.0005, center.longitude + size + 0.0005),
        LatLng(center.latitude - size + 0.0005, center.longitude + size + 0.0005),
      ],
      color: color,
      isFilled: true,
    );
  }

  Widget _buildMapTool(IconData icon, VoidCallback onTap, bool active, Color accent, bool isDark) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: active ? accent.withOpacity(0.2) : (isDark ? AppColors.surfaceDark : Colors.white).withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? accent : (isDark ? Colors.white12 : Colors.black12)),
        ),
        child: Icon(icon, color: active ? accent : (isDark ? Colors.white70 : Colors.black54), size: 20),
      ),
    );
  }

  Widget _buildStatusDot(Color color) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color, blurRadius: 4, spreadRadius: 1)],
      ),
    );
  }
}

class _GlowIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _GlowIcon({required this.icon, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 10)],
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        Text(label, style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDark;
  const _LegendItem({required this.color, required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 3)])),
        const SizedBox(width: 8),
        Text(label, 
          style: TextStyle(
            color: isDark ? Colors.white70 : AppColors.textSecondaryLight, 
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
