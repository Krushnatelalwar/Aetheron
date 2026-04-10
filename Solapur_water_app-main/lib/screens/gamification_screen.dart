import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/leaderboard_card.dart';

class GamificationScreen extends StatelessWidget {
  const GamificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    final List<Map<String, dynamic>> leaderboard = [
      {'rank': 1, 'name': 'Aditya R.', 'ward': 'Ward 02', 'points': 1250},
      {'rank': 2, 'name': 'You', 'ward': 'Ward 12', 'points': 450, 'isMe': true},
      {'rank': 3, 'name': 'Sneha K.', 'ward': 'Ward 15', 'points': 420},
      {'rank': 4, 'name': 'Rajesh M.', 'ward': 'Ward 04', 'points': 390},
      {'rank': 5, 'name': 'Pooja V.', 'ward': 'Ward 08', 'points': 310},
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('CITIZEN REWARDS'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // User Rank Overview
            HolographicPanel(
              glowColor: AppColors.accentGreen,
              child: Column(
                children: [
                   Text('YOUR IMPACT SCORE', 
                    style: TextStyle(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                      fontSize: 11, 
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('450 ECOPOINTS', 
                    style: TextStyle(
                      color: AppColors.accentGreen, 
                      fontSize: 24, 
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMiniBadge(Icons.emoji_events, 'Rank #2', isDark),
                      _buildMiniBadge(Icons.check_circle, '3 Reports', isDark),
                      _buildMiniBadge(Icons.bolt, '12 Streak', isDark),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Leaderboard
            Align(
              alignment: Alignment.centerLeft,
              child: Text('WARD LEADERS (SOLAPUR)', 
                style: TextStyle(
                  color: accentColor, 
                  fontSize: 11, 
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...leaderboard.map((u) => LeaderboardCard(
              rank: u['rank'] as int,
              name: u['name'] as String,
              ward: u['ward'] as String,
              points: u['points'] as int,
              isCurrentUser: u['isMe'] == true,
            )),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniBadge(IconData icon, String text, bool isDark) {
    return Column(
      children: [
        Icon(icon, color: isDark ? Colors.white : Colors.black87, size: 20),
        const SizedBox(height: 4),
        Text(text, 
          style: TextStyle(
            color: isDark ? Colors.white70 : AppColors.textSecondaryLight, 
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
