import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../services/device_service.dart';
import '../services/auth_service.dart';
import '../models/device_model.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/glowing_button.dart';

class IoTDeviceManagerScreen extends StatefulWidget {
  const IoTDeviceManagerScreen({super.key});

  @override
  State<IoTDeviceManagerScreen> createState() => _IoTDeviceManagerScreenState();
}

class _IoTDeviceManagerScreenState extends State<IoTDeviceManagerScreen> {
  // Form controllers
  final _nodeIdController = TextEditingController();
  final _coordController = TextEditingController();
  String _selectedWard = 'Indira Nagar';
  String _selectedType = 'Pressure Sensor';
  bool _isActive = true;
  bool _formExpanded = true;
  bool _isSaving = false;

  final List<String> _wards = ['Indira Nagar', 'Gandhi Ward', 'Civil Lines', 'Shivaji Nagar', 'Ward 7 West', 'Ward 12 North'];

  @override
  void dispose() {
    _nodeIdController.dispose();
    _coordController.dispose();
    super.dispose();
  }

  Future<void> _registerDevice() async {
    if (_nodeIdController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Node ID')),
      );
      return;
    }

    final coords = _coordController.text.split(',');
    double lat = 17.6599;
    double lon = 75.9064;
    if (coords.length == 2) {
      lat = double.tryParse(coords[0].trim()) ?? lat;
      lon = double.tryParse(coords[1].trim()) ?? lon;
    }

    setState(() => _isSaving = true);

    final device = DeviceModel(
      id: _nodeIdController.text.trim(),
      ward: _selectedWard,
      type: _selectedType == 'Valve Controller' ? DeviceType.valveController : DeviceType.pressureSensor,
      latitude: lat,
      longitude: lon,
      status: _isActive ? DeviceStatus.active : DeviceStatus.inactive,
      pressure: 45.0,
    );

    await Provider.of<DeviceService>(context, listen: false).addDevice(device);

    if (mounted) {
      setState(() {
        _isSaving = false;
        _formExpanded = false;
        _nodeIdController.clear();
        _coordController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.accentGreen,
          content: Text('✅ Device ${device.id} provisioned successfully!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;
    final isAdmin = Provider.of<AuthService>(context).isAdmin;

    if (!isAdmin) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, size: 64, color: AppColors.alertRed),
              const SizedBox(height: 16),
              const Text('Admin Access Required', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GlowingButton(text: 'GO BACK', onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('JalNirnay AI', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 16)),
            const Text('IoT Device Manager', style: TextStyle(fontSize: 10, letterSpacing: 2, color: Colors.white54)),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.hub, color: accentColor, size: 20),
          ),
        ],
      ),
      body: Consumer<DeviceService>(builder: (context, deviceService, _) {
        final activeCount = deviceService.devices.where((d) => d.status != DeviceStatus.inactive).length;

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // --- PROVISION NEW NODE SECTION ---
                  HolographicPanel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => setState(() => _formExpanded = !_formExpanded),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(Icons.add_circle, color: accentColor),
                                const SizedBox(width: 12),
                                const Text('Provision New Node', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const Spacer(),
                                AnimatedRotation(
                                  turns: _formExpanded ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(Icons.expand_more, color: accentColor),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_formExpanded) ...[
                          Divider(color: accentColor.withOpacity(0.1), height: 1),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: _buildFormField('Node ID', _nodeIdController, 'e.g. SN-442', isDark, accentColor)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _buildFieldLabel('Ward Name', accentColor),
                                          const SizedBox(height: 6),
                                          _buildDropdown(_selectedWard, _wards, (val) => setState(() => _selectedWard = val!), isDark, accentColor),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _buildFormField('Geospatial Coordinates', _coordController, '17.6599, 75.9064', isDark, accentColor),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _buildFieldLabel('Device Type', accentColor),
                                          const SizedBox(height: 6),
                                          _buildDropdown(_selectedType, ['Pressure Sensor', 'Valve Controller'],
                                              (val) => setState(() => _selectedType = val!), isDark, accentColor),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _buildFieldLabel('Initial Status', accentColor),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text('Off', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12)),
                                              Switch(
                                                value: _isActive,
                                                onChanged: (val) => setState(() => _isActive = val),
                                                activeColor: accentColor,
                                              ),
                                              Text('On', style: TextStyle(color: accentColor, fontSize: 12, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _isSaving
                                    ? const Center(child: CircularProgressIndicator())
                                    : GlowingButton(
                                        text: 'REGISTER DEVICE',
                                        isFullWidth: true,
                                        icon: Icons.sensors,
                                        onPressed: _registerDevice,
                                      ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- DEVICE LIST HEADER ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ACTIVE NETWORK',
                        style: TextStyle(color: accentColor.withOpacity(0.8), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: accentColor.withOpacity(0.5), blurRadius: 4)],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('$activeCount Nodes Online',
                              style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // --- DEVICE CARDS ---
                  ...deviceService.devices.map((device) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildDeviceCard(device, isDark, accentColor, deviceService),
                      )),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildDeviceCard(DeviceModel device, bool isDark, Color accentColor, DeviceService service) {
    Color borderColor;
    Color statusColor;
    String statusLabel;

    switch (device.status) {
      case DeviceStatus.active:
        borderColor = accentColor;
        statusColor = accentColor;
        statusLabel = 'Active';
        break;
      case DeviceStatus.lowPressure:
        borderColor = Colors.orange;
        statusColor = Colors.orange;
        statusLabel = 'Low Pressure';
        break;
      case DeviceStatus.inactive:
        borderColor = Colors.grey.shade700;
        statusColor = Colors.grey;
        statusLabel = 'Offline';
        break;
    }

    return Opacity(
      opacity: device.status == DeviceStatus.inactive ? 0.65 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0f2323).withOpacity(0.7) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: borderColor, width: 4)),
          boxShadow: [BoxShadow(color: borderColor.withOpacity(0.1), blurRadius: 8)],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: borderColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    device.type == DeviceType.valveController ? Icons.settings_input_component : Icons.speed,
                    color: borderColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${device.id}: ${device.typeLabel}',
                          style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(device.ward, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Text(statusLabel.toUpperCase(),
                      style: TextStyle(color: statusColor, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (device.status == DeviceStatus.inactive)
              Text('Critical: No heartbeat detected.',
                  style: const TextStyle(color: AppColors.alertRed, fontSize: 10, fontStyle: FontStyle.italic))
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CURRENT READING', style: TextStyle(color: Colors.white38, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              device.pressure.toStringAsFixed(1),
                              style: TextStyle(color: borderColor, fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 3, left: 4),
                              child: Text('PSI', style: TextStyle(color: Colors.white38, fontSize: 10)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text('Flow: ${device.flowRate.toStringAsFixed(1)} L/min',
                      style: const TextStyle(color: Colors.white38, fontSize: 10)),
                ],
              ),

              if (device.type == DeviceType.valveController) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MANUAL OVERRIDES',
                          style: TextStyle(color: accentColor, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _buildValveButton('OPEN', Colors.green, () => service.toggleValve(device.id, 'OPEN'))),
                          const SizedBox(width: 6),
                          Expanded(child: _buildValveButton('CLOSE', Colors.red, () => service.toggleValve(device.id, 'CLOSE'))),
                          const SizedBox(width: 6),
                          Expanded(child: _buildValveButton('AUTO', accentColor, () => service.toggleValve(device.id, 'AUTO'))),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],

            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Last Uplink: Just now', style: const TextStyle(color: Colors.white24, fontSize: 9)),
                Row(
                  children: [
                    Icon(Icons.wifi,
                        size: 10,
                        color: device.status == DeviceStatus.inactive ? Colors.grey : accentColor),
                    const SizedBox(width: 4),
                    Text(
                      device.status == DeviceStatus.inactive ? 'No Signal' : 'Strong',
                      style: TextStyle(
                          color: device.status == DeviceStatus.inactive ? Colors.grey : accentColor, fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValveButton(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController ctrl, String hint, bool isDark, Color accentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, accentColor),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: isDark ? Colors.white24 : Colors.black26, fontSize: 12),
            filled: true,
            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: accentColor.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: accentColor.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: accentColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String value, List<String> items, ValueChanged<String?> onChanged, bool isDark, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accentColor.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: isDark ? const Color(0xFF1a3a3a) : Colors.white,
          style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 12),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Text _buildFieldLabel(String label, Color accentColor) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(color: accentColor.withOpacity(0.7), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 2),
    );
  }
}
