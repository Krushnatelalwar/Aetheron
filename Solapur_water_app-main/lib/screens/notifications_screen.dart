import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../services/notification_service.dart';
import '../services/auth_service.dart';

import '../widgets/holographic_panel.dart';
import '../widgets/glowing_button.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  void _sendGlobalUpdate() async {
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) return;

    final notifService = Provider.of<NotificationService>(context, listen: false);
    notifService.sendBroadcast(
      _titleController.text,
      _bodyController.text,
    );

    if (mounted) {
      _titleController.clear();
      _bodyController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.primary,
          content: Text('Update broadcasted to all citizens!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authService = Provider.of<AuthService>(context);
    final isAdmin = authService.isAdmin;
    final notifService = Provider.of<NotificationService>(context);
    final notifications = notifService.notifications;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(isAdmin ? 'COMMAND BROADCAST' : 'CITIZEN ALERTS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () => notifService.markAllAsRead(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (isAdmin) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text('SEND QUICK UPDATE', 
                  style: TextStyle(
                    color: isDark ? AppColors.primary : AppColors.secondary, 
                    fontSize: 11, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              HolographicPanel(
                child: Column(
                  children: [
                    TextField(
                      controller: _titleController,
                      style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Notification Title',
                        hintStyle: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                        border: InputBorder.none,
                      ),
                    ),
                    Divider(color: isDark ? Colors.white10 : Colors.black12),
                    TextField(
                      controller: _bodyController,
                      maxLines: 3,
                      style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Message Body...',
                        hintStyle: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlowingButton(
                      text: 'BROADCAST TO ALL CITIZENS',
                      isFullWidth: true,
                      onPressed: _sendGlobalUpdate,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],

            Align(
              alignment: Alignment.centerLeft,
              child: Text(isAdmin ? 'SENT HISTORY' : 'RECENT ALERTS', 
                style: TextStyle(
                  color: isDark ? AppColors.primary : AppColors.secondary, 
                  fontSize: 11, 
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...notifications.reversed.map((n) => _buildNotifCard(n, isDark)).toList(),
            if (notifications.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text('No recent alerts', 
                  style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotifCard(dynamic n, bool isDark) {
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: HolographicPanel(
        padding: const EdgeInsets.all(12),
        glowColor: n.isRead ? Colors.transparent : accentColor,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: accentColor.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.notifications_active, color: accentColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(n.title, 
                        style: TextStyle(
                          color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 14,
                        ),
                      ),
                      if (!n.isRead) 
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(n.body, 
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
      ),
    );
  }
}
