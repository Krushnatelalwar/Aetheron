import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../widgets/reusable_components.dart';
import '../l10n/app_localizations.dart';

class RainfallScreen extends StatelessWidget {
  const RainfallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: Text(l10n.get('rainfall_pred')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Main Forecast
          GlassCard(
            borderColor: AppColors.primary,
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Icon(Icons.cloudy_snowing, size: 64, color: AppColors.primary),
                const SizedBox(height: 16),
                const Text('Today', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                Text('Heavy Rainfall Expected (45mm)', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.7))),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.water_drop, color: AppColors.primary, size: 16),
                    const SizedBox(width: 4),
                    Text('80% Probability', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          Text('Weekly Forecast', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          
          _buildForecastCard('Tomorrow', '20mm', Icons.cloud, '45%', Colors.white),
          const SizedBox(height: 12),
          _buildForecastCard('Wednesday', '5mm', Icons.cloud_outlined, '10%', Colors.grey),
          const SizedBox(height: 12),
          _buildForecastCard('Thursday', '0mm', Icons.wb_sunny, '0%', Colors.amber),
        ],
      ),
    );
  }

  Widget _buildForecastCard(String day, String amount, IconData icon, String prob, Color iconColor) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                  Text(amount, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(prob, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
