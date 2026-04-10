import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';

import '../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/sensor_stream_service.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/data_stat_card.dart';
import '../widgets/glowing_button.dart';

class CitizenDashboard extends StatelessWidget {
  const CitizenDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;
    final isAdmin = auth.isAdmin;
    final notifications = Provider.of<NotificationService>(context);
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'JALNIRNAY COMMAND',
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                          ),
                        ),
                        Text(
                          'Welcome, ${user?.name ?? "Citizen"}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textPrimaryLight,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                  _buildNotificationBadge(context, notifications.unreadCount, isDark),
                ],
              ),
              const SizedBox(height: 32),

              // Main Stats Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.35,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  DataStatCard(
                    title: 'JALPOINTS',
                    value: user?.jalPoints.toString() ?? "0",
                    icon: Icons.water_drop,
                    color: AppColors.primary,
                  ),
                  DataStatCard(
                    title: 'ECOPOINTS',
                    value: user?.ecoPoints.toString() ?? "0",
                    icon: Icons.eco,
                    color: AppColors.accentGreen,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Ward Specific Stats
              Consumer<SensorStreamService>(
                builder: (context, sensorService, _) {
                  return StreamBuilder<Map<String, dynamic>>(
                    stream: sensorService.sensorStream,
                    builder: (context, snapshot) {
                      final data = snapshot.data ?? {'pressure': 0.0, 'tankLevel': 0.0};
                      final pressureStr = (data['pressure'] as num).toStringAsFixed(1);
                      final tankLevel = (data['tankLevel'] as num).toDouble();
                      
                      return HolographicPanel(
                        child: Column(
                          children: [
                            _buildProgressStat(
                              label: l10n.wardInequalityScore,
                              value: 0.75, // Still 75% for simulated equality score
                              color: AppColors.primary,
                              percentageText: '75%',
                              isDark: isDark,
                            ),
                            Divider(color: isDark ? Colors.white10 : Colors.black12, height: 24),
                            _buildProgressStat(
                              label: "${l10n.pressureStatus} ($pressureStr PSI)",
                              value: (data['pressure'] as num).toDouble() / 100.0, // Scale to 0-1
                              color: AppColors.accentGreen,
                              percentageText: (data['pressure'] as num) > 40 ? 'Optimal' : 'Checking...',
                              isDark: isDark,
                            ),
                            Divider(color: isDark ? Colors.white10 : Colors.black12, height: 24),
                            _buildProgressStat(
                              label: "Tank Level",
                              value: tankLevel / 100.0,
                              color: Colors.blueAccent,
                              percentageText: '${tankLevel.toInt()}%',
                              isDark: isDark,
                            ),
                          ],
                        ),
                      );
                    }
                  );
                },
              ),
              const SizedBox(height: 32),

              // Municipality Updates
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.municipalityUpdates.toUpperCase(),
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                        fontSize: 14, 
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'VIEW ALL',
                    style: TextStyle(color: accentColor, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (notifications.notifications.isNotEmpty)
                ...notifications.notifications.reversed.take(1).map((n) => 
                  _buildUpdateCard(
                    title: n.title,
                    desc: n.body,
                    time: 'NEW',
                    isDark: isDark,
                    accentColor: accentColor,
                  )
                )
              else
                _buildUpdateCard(
                  title: 'Infrastructure Maintenance',
                  desc: 'Main pipeline optimization in Ward 12 starting Saturday.',
                  time: '2h ago',
                  isDark: isDark,
                  accentColor: accentColor,
                ),
              const SizedBox(height: 32),

              // Quick Actions
              Text(
                l10n.quickActions.toUpperCase(),
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                  fontSize: 14, 
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GlowingButton(
                      text: 'REPORT ISSUE',
                      icon: Icons.report_problem,
                      onPressed: () => Navigator.pushNamed(context, '/report_issue'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlowingButton(
                      text: 'WHATSAPP',
                      icon: Icons.chat,
                      color: Colors.green,
                      onPressed: () async {
                        final url = Uri.parse("https://wa.me/919322242762?text=${Uri.encodeComponent('Hi JalNirnay AI, I need assistance with a water-related issue.')}");
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not launch WhatsApp')));
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GlowingButton(
                      text: 'RAINFALL',
                      icon: Icons.umbrella,
                      color: Colors.blueAccent,
                      onPressed: () => Navigator.pushNamed(context, '/rainfall'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlowingButton(
                      text: 'REWARDS',
                      icon: Icons.emoji_events,
                      color: Colors.amber,
                      onPressed: () => Navigator.pushNamed(context, '/gamification'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Admin Portal Shortcut - ONLY SHOWN IF ADMIN
              if (isAdmin) ...[
                Text(
                  'ADMIN OPERATIONAL HUB',
                  style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
                const SizedBox(height: 16),
                HolographicPanel(
                  child: Column(
                    children: [
                      _buildAdminLink(context, 'Operational Command Center', Icons.analytics, '/main', accentColor, isDark),
                      Divider(color: isDark ? Colors.white10 : Colors.black12, height: 16),
                      _buildAdminLink(context, 'Pressure / Valve Control', Icons.settings_input_component, '/pressure_control', accentColor, isDark),
                      Divider(color: isDark ? Colors.white10 : Colors.black12, height: 16),
                      _buildAdminLink(context, 'Digital Twin Simulation', Icons.model_training, '/simulation', accentColor, isDark),
                      Divider(color: isDark ? Colors.white10 : Colors.black12, height: 16),
                      _buildAdminLink(context, 'Broadcast Notification', Icons.campaign, '/notifications', accentColor, isDark),
                    ],
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminLink(BuildContext context, String label, IconData icon, String route, Color accent, bool isDark) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(width: 12),
          Text(label, 
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.textPrimaryLight, 
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Icon(Icons.arrow_forward_ios, 
            color: isDark ? Colors.white24 : Colors.black26, 
            size: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationBadge(BuildContext context, int count, bool isDark) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(Icons.notifications_none, color: isDark ? Colors.white : AppColors.textPrimaryLight),
          onPressed: () => Navigator.pushNamed(context, '/notifications'),
        ),
        if (count > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: AppColors.alertRed, shape: BoxShape.circle),
              child: Text(
                count.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProgressStat({
    required String label, 
    required double value, 
    required Color color, 
    required String percentageText,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, 
              style: TextStyle(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                fontSize: 12,
              ),
            ),
            Text(percentageText, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: value,
          backgroundColor: isDark ? Colors.white12 : Colors.black12,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }

  Widget _buildUpdateCard({
    required String title, 
    required String desc, 
    required String time, 
    required bool isDark,
    required Color accentColor,
  }) {
    return HolographicPanel(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: accentColor, size: 20),
          const SizedBox(width: 12),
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
                Text(
                  desc,
                  style: TextStyle(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(time, 
            style: TextStyle(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
