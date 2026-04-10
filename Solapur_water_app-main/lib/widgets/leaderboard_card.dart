import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'holographic_panel.dart';

class LeaderboardCard extends StatelessWidget {
  final int rank;
  final String name;
  final String ward;
  final int points;
  final bool isCurrentUser;

  const LeaderboardCard({
    super.key,
    required this.rank,
    required this.name,
    required this.ward,
    required this.points,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: HolographicPanel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        glowColor: isCurrentUser ? AppColors.accentGreen : accentColor,
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _getRankColor(rank, isDark).withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: _getRankColor(rank, isDark), width: 1.5),
              ),
              child: Center(
                child: Text(
                  rank.toString(),
                  style: TextStyle(
                    color: _getRankColor(rank, isDark),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: isCurrentUser 
                        ? AppColors.accentGreen 
                        : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    ward,
                    style: TextStyle(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              points.toString(),
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'pts',
              style: TextStyle(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRankColor(int rank, bool isDark) {
    if (rank == 1) return Colors.amber;
    if (rank == 2) return isDark ? Colors.grey[400]! : Colors.grey[600]!;
    if (rank == 3) return Colors.brown[300]!;
    return isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
  }
}
