import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/theme.dart';
import '../l10n/app_localizations.dart';
import 'report_issue_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: Text(l10n.get('smart_map')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: LatLng(17.6599, 75.9064), // Solapur coordinates
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.solapurwater',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: const LatLng(17.6650, 75.9100),
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.water_drop, color: Colors.blue, size: 30),
                  ),
                  Marker(
                    point: const LatLng(17.6500, 75.9000),
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.warning, color: Colors.red, size: 30),
                  ), // Issue location
                ],
              ),
            ],
          ),
          
          // Map Overlays (Zoom Controls)
          Positioned(
            right: 16,
            bottom: 100,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoomIn',
                  backgroundColor: AppColors.bgDark,
                  foregroundColor: AppColors.primary,
                  onPressed: () {
                    _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1);
                  },
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoomOut',
                  backgroundColor: AppColors.bgDark,
                  foregroundColor: AppColors.primary,
                  onPressed: () {
                    _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1);
                  },
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.bgDark,
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportIssueScreen()));
        },
        icon: const Icon(Icons.report_problem),
        label: Text(l10n.get('report_issue')),
      ),
    );
  }
}
