import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../widgets/holographic_panel.dart';
import '../l10n/app_localizations.dart';
import '../services/notification_service.dart';
import '../services/complaint_service.dart';
import '../models/complaint_model.dart';
import 'dart:io';
import 'package:intl/intl.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final TextEditingController _broadcastController = TextEditingController();
  final List<Map<String, dynamic>> _zones = [
    {'name': 'Zone A (North)', 'status': 'NORMAL', 'color': Colors.greenAccent},
    {'name': 'Zone B (Downtown)', 'status': 'CRITICAL', 'color': Colors.redAccent},
    {'name': 'Zone C (South)', 'status': 'LOW', 'color': Colors.amber},
  ];

  void _updateIssueStatus(ComplaintService service, String id, ComplaintStatus status) {
    service.updateStatus(id, status);
    
    String msg = status == ComplaintStatus.resolved ? 'Issue marked as resolved!' : 'Issue status updated!';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.accentGreen),
    );
  }

  void _verifyIssue(String id) {
    // Logic for awarding points can be added here
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Complaint verified! Citizen awarded 50 JalPoints.'), 
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  void _sendBroadcast(NotificationService service) {
    if (_broadcastController.text.isEmpty) return;
    
    service.sendBroadcast("ADMIN ALERT", _broadcastController.text);
    _broadcastController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.amber,
        content: Text('CITY-WIDE BROADCAST SENT SUCCESSFULLY'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;
    final notificationService = Provider.of<NotificationService>(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('ADMIN CONTROL PANEL'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Broadcast Box
          HolographicPanel(
            glowColor: Colors.amber,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.campaign, color: Colors.amber),
                    const SizedBox(width: 8),
                    Text('BROADCAST NOTIFICATION', 
                      style: TextStyle(
                        fontSize: 13, 
                        fontWeight: FontWeight.bold, 
                        color: isDark ? Colors.white : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _broadcastController,
                  style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Enter alert message for all citizens...',
                    hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black38),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendBroadcast(notificationService),
                ),
                Divider(color: isDark ? Colors.white10 : Colors.black12),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _sendBroadcast(notificationService),
                    child: const Text('SEND ALERT', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Pressure Zones
          Text('NETWORK PRESSURE ZONES', 
            style: TextStyle(
              fontSize: 11, 
              fontWeight: FontWeight.bold, 
              color: accentColor, 
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          ..._zones.map((zone) {
            final color = zone['color'] as Color;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: HolographicPanel(
                glowColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(zone['name'], 
                        style: TextStyle(
                          color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text(zone['status'], style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            );
          }),
          
          const SizedBox(height: 32),
          
          // Reported Issues
          Text('ACTIVE REPORTED ISSUES', 
            style: TextStyle(
              fontSize: 11, 
              fontWeight: FontWeight.bold, 
              color: accentColor, 
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Consumer<ComplaintService>(
            builder: (context, complaintService, child) {
              final activeComplaints = complaintService.complaints
                  .where((c) => c.status != ComplaintStatus.resolved)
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
                                      Icons.warning_amber_rounded, 
                                      color: issue.status == ComplaintStatus.inProgress ? Colors.blueAccent : AppColors.alertRed,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text('${issue.category} - ${issue.address}', 
                                        style: TextStyle(
                                          color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                                          fontWeight: FontWeight.bold, 
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(issue.status).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        issue.status.name.toUpperCase(),
                                        style: TextStyle(color: _getStatusColor(issue.status), fontSize: 9, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(issue.description, 
                                  style: TextStyle(
                                    color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text('ID: ${issue.id} • ${DateFormat('MMM dd, HH:mm').format(issue.createdAt)}', 
                                  style: TextStyle(
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                                    fontSize: 10,
                                  ),
                                ),
                                const Divider(color: Colors.white10),
                                Wrap(
                                  alignment: WrapAlignment.end,
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _verifyIssue(issue.id),
                                      icon: const Icon(Icons.verified, size: 14, color: Colors.blueAccent),
                                      label: const Text('VERIFY', style: TextStyle(color: Colors.blueAccent, fontSize: 11)),
                                    ),
                                    if (issue.status == ComplaintStatus.pending)
                                      TextButton.icon(
                                        onPressed: () => _updateIssueStatus(complaintService, issue.id, ComplaintStatus.inProgress),
                                        icon: const Icon(Icons.play_circle_outline, size: 14, color: Colors.amber),
                                        label: const Text('START', style: TextStyle(color: Colors.amber, fontSize: 11)),
                                      ),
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
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Color _getStatusColor(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.pending: return AppColors.alertRed;
      case ComplaintStatus.inProgress: return Colors.amber;
      case ComplaintStatus.resolved: return AppColors.accentGreen;
      case ComplaintStatus.rejected: return Colors.grey;
    }
  }
}
