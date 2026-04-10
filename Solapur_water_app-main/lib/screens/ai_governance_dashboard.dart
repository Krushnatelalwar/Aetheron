import 'package:fl_chart/fl_chart.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/animated_chart.dart';
import '../widgets/data_stat_card.dart';
import '../services/sensor_stream_service.dart';
import 'package:provider/provider.dart';
import '../services/notification_service.dart';
import '../services/complaint_service.dart';
import '../models/complaint_model.dart';
// Provider imported already above

class AIGovernanceDashboard extends StatefulWidget {
  const AIGovernanceDashboard({super.key});

  @override
  State<AIGovernanceDashboard> createState() => _AIGovernanceDashboardState();
}

class _AIGovernanceDashboardState extends State<AIGovernanceDashboard> {
  final TextEditingController _messageController = TextEditingController();

  void _updateIssueStatus(ComplaintService service, String id, ComplaintStatus status) {
    service.updateStatus(id, status);
  }

  void _verifyIssue(String id) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Complaint verified! Citizen awarded 50 JalPoints.'), 
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  void _sendQuickNotification() {
    if (_messageController.text.trim().isEmpty) return;
    
    final notificationService = Provider.of<NotificationService>(context, listen: false);
    notificationService.sendBroadcast(
      'MUNICIPAL ALERT',
      _messageController.text.trim(),
    );
    
    _messageController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Broadcast sent successfully!'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('ADMIN OPERATIONAL HUB'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Admin Quick-Access Row
            Row(
              children: [
                Expanded(
                  child: _buildQuickAccessCard(
                    context,
                    icon: Icons.router_outlined,
                    label: 'IoT Devices',
                    count: '4 Online',
                    color: accentColor,
                    route: '/iot_devices',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickAccessCard(
                    context,
                    icon: Icons.settings_input_component,
                    label: 'Valve Control',
                    count: '1 Alert',
                    color: AppColors.alertRed,
                    route: '/admin_ai_control',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickAccessCard(
                    context,
                    icon: Icons.electric_bolt,
                    label: 'AI Recs',
                    count: '2 Pending',
                    color: Colors.amber,
                    route: '/admin_ai_control',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Message Center
            Text(
              'QUICK NOTIFICATION CENTER',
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
                children: [
                   TextField(
                    controller: _messageController,
                    style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 13),
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Type city-wide alert (e.g. Ward 4 maintenance)...',
                      hintStyle: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      border: InputBorder.none,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _sendQuickNotification,
                        icon: const Icon(Icons.campaign, size: 18),
                        label: const Text('SEND BROADCAST', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Analytics Header
            Text(
              'NETWORK INTEGRITY ANALYTICS',
              style: TextStyle(
                color: accentColor, 
                fontSize: 11, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            
            // Leak Probability Chart
            HolographicPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('LEAK PROBABILITY (24H FORECAST)', 
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 150,
                    child: const AnimatedChart(
                      spots: [
                        FlSpot(0, 5),
                        FlSpot(1, 4),
                        FlSpot(2, 6),
                        FlSpot(3, 12),
                        FlSpot(4, 15),
                        FlSpot(5, 8),
                        FlSpot(6, 4),
                      ],
                      color: AppColors.alertRed,
                      minY: 0,
                      maxY: 20,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Performance Stats
            Text(
              'DMA PERFORMANCE',
              style: TextStyle(
                color: accentColor, 
                fontSize: 11, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.5,
              ),
            ),
            Consumer<SensorStreamService>(
              builder: (context, sensorService, _) {
                return StreamBuilder<Map<String, dynamic>>(
                  stream: sensorService.sensorStream,
                  builder: (context, snapshot) {
                    final data = snapshot.data ?? {'pressure': 65.0, 'tankLevel': 78.0, 'flowRate': 12.5};
                    
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 1.45,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        DataStatCard(
                          title: 'AVG PRESSURE',
                          value: '${(data['pressure'] as num).toStringAsFixed(1)} PSI',
                          icon: Icons.speed,
                          color: AppColors.primary,
                        ),
                        DataStatCard(
                          title: 'TANK LEVEL',
                          value: '${(data['tankLevel'] as num).toStringAsFixed(1)}%',
                          icon: Icons.waves,
                          color: Colors.blueAccent,
                        ),
                        DataStatCard(
                          title: 'FLOW RATE',
                          value: '${(data['flowRate'] as num).toStringAsFixed(1)} L/s',
                          icon: Icons.water,
                          color: AppColors.accentGreen,
                        ),
                        DataStatCard(
                          title: 'LEAK STATUS',
                          value: (data['pressure'] as num) > 80 ? 'HIGH' : 'LOW',
                          icon: Icons.security,
                          color: (data['pressure'] as num) > 80 ? AppColors.alertRed : AppColors.accentGreen,
                        ),
                      ],
                    );
                  }
                );
              },
            ),
            const SizedBox(height: 32),

            // Reported Issues Operational Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ACTIVE REPORTED ISSUES',
                  style: TextStyle(
                    color: accentColor, 
                    fontSize: 11, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 1.5,
                  ),
                ),
                Text('VIEW ALL', style: TextStyle(color: accentColor, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 16),
            Consumer<ComplaintService>(
              builder: (context, complaintService, child) {
                final activeComplaints = complaintService.complaints
                    .where((c) => c.status != ComplaintStatus.resolved)
                    .take(3) // Only show top 3 on dashboard
                    .toList();
                    
                if (activeComplaints.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text('No active issues reported', 
                        style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                      ),
                    ),
                  );
                }

                return Column(
                  children: activeComplaints.map((issue) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: HolographicPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (issue.photoUrl != null) 
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              child: Image.file(
                                File(issue.photoUrl!),
                                height: 120,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  height: 120,
                                  color: Colors.black12,
                                  child: const Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.report_problem, 
                                      color: issue.status == ComplaintStatus.inProgress ? Colors.blueAccent : AppColors.alertRed,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('${issue.category} - ${issue.address}', 
                                            style: TextStyle(
                                              color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                                              fontWeight: FontWeight.bold, 
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text('ID: ${issue.id} • ${issue.status.name.toUpperCase()}', 
                                            style: TextStyle(
                                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (issue.description.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    issue.description,
                                    style: TextStyle(
                                      color: isDark ? Colors.white70 : Colors.black87,
                                      fontSize: 13,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _verifyIssue(issue.id),
                                  icon: const Icon(Icons.verified, size: 14, color: Colors.blueAccent),
                                  label: const Text('VERIFY', style: TextStyle(color: Colors.blueAccent, fontSize: 11)),
                                ),
                                const SizedBox(width: 8),
                                if (issue.status == ComplaintStatus.pending)
                                  TextButton.icon(
                                    onPressed: () => _updateIssueStatus(complaintService, issue.id, ComplaintStatus.inProgress),
                                    icon: const Icon(Icons.play_circle_outline, size: 14, color: Colors.amber),
                                    label: const Text('START', style: TextStyle(color: Colors.amber, fontSize: 11)),
                                  ),
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  onPressed: () => _updateIssueStatus(complaintService, issue.id, ComplaintStatus.resolved),
                                  icon: const Icon(Icons.check_circle, size: 14, color: AppColors.accentGreen),
                                  label: const Text('RESOLVE', style: TextStyle(color: AppColors.accentGreen, fontSize: 11)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            
            const SizedBox(height: 32),

            // Ward Inequality Logic
            HolographicPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WARD INEQUALITY SCORE (GINI)', 
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildGiniBar('Ward 14 (High Demand)', 0.85, AppColors.alertRed, isDark),
                  const SizedBox(height: 12),
                  _buildGiniBar('Ward 02 (Optimal)', 0.22, AppColors.accentGreen, isDark),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildGiniBar(String label, double val, Color color, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, 
              style: TextStyle(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                fontSize: 11,
              ),
            ),
            Text(val.toString(), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: val,
          backgroundColor: isDark ? Colors.white10 : Colors.black12,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
      ],
    );
  }

  Widget _buildQuickAccessCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String count,
    required Color color,
    required String route,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 9, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(count, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
