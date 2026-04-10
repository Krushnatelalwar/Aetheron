import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';

import '../main.dart';
import '../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../widgets/holographic_panel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('PROFILE & SETTINGS'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // User Profile Header
            HolographicPanel(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: accentColor.withOpacity(0.2),
                    child: Icon(Icons.person, color: accentColor, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? 'Citizen', 
                          style: TextStyle(
                            color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                            fontWeight: FontWeight.bold, 
                            fontSize: 18,
                          ),
                        ),
                        Text(auth.isAdmin 
                          ? 'Admin ID: SOL-MUNI-ADMIN-01' 
                          : 'Citizen ID: ${user?.id ?? "N/A"}', 
                          style: TextStyle(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.accentGreen.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                    child: Text(auth.isAdmin ? 'GOVERNANCE' : 'VERIFIED', 
                      style: const TextStyle(color: AppColors.accentGreen, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            if (auth.isAdmin) ...[
              const SizedBox(height: 12),
              HolographicPanel(
                glowColor: Colors.blueAccent,
                child: Row(
                  children: [
                    const Icon(Icons.verified_user, color: Colors.blueAccent, size: 20),
                    const SizedBox(width: 8),
                    Text('Municipal Authority Role', 
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.textPrimaryLight,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),

            // Language Picker
            _buildSettingSection(
              title: 'LOCALIZATION',
              accentColor: accentColor,
              child: HolographicPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildLanguageItem(context, 'English', const Locale('en'), localeProvider, isDark, accentColor),
                    Divider(color: isDark ? Colors.white10 : Colors.black12, height: 1),
                    _buildLanguageItem(context, 'हिन्दी', const Locale('hi'), localeProvider, isDark, accentColor),
                    Divider(color: isDark ? Colors.white10 : Colors.black12, height: 1),
                    _buildLanguageItem(context, 'मराठी', const Locale('mr'), localeProvider, isDark, accentColor),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Theme Toggle
            _buildSettingSection(
              title: 'PREFERENCES',
              accentColor: accentColor,
              child: HolographicPanel(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Dark Mode', 
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.textPrimaryLight,
                      ),
                    ),
                    Switch(
                      value: isDark, // Use theme.brightness or provider value
                      activeColor: AppColors.primary,
                      onChanged: (val) => themeProvider.toggleTheme(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Help & Support
            _buildSettingSection(
              title: 'SUPPORT',
              accentColor: accentColor,
              child: Column(
                children: [
                  _buildActionRow(Icons.help_outline, 'Help Center', () {}, isDark, accentColor),
                  _buildActionRow(Icons.policy_outlined, 'Privacy Policy', () {}, isDark, accentColor),
                  _buildActionRow(Icons.logout, 'Logout', () {
                    auth.logout();
                    Navigator.pushReplacementNamed(context, '/login');
                  }, isDark, accentColor, isDestructive: true),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingSection({required String title, required Widget child, required Color accentColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, 
            style: TextStyle(
              color: accentColor, 
              fontSize: 11, 
              fontWeight: FontWeight.bold, 
              letterSpacing: 1.2,
            ),
          ),
        ),
        child,
      ],
    );
  }

  Widget _buildLanguageItem(BuildContext context, String label, Locale locale, LocaleProvider provider, bool isDark, Color accent) {
    bool isSelected = provider.locale.languageCode == locale.languageCode;
    return InkWell(
      onTap: () => provider.setLocale(locale),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, 
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.textPrimaryLight,
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: accent, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildActionRow(IconData icon, String label, VoidCallback onTap, bool isDark, Color accent, {bool isDestructive = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: HolographicPanel(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(icon, color: isDestructive ? AppColors.alertRed : accent),
          title: Text(label, 
            style: TextStyle(
              color: isDestructive 
                ? AppColors.alertRed 
                : (isDark ? Colors.white : AppColors.textPrimaryLight),
            ),
          ),
          trailing: Icon(Icons.chevron_right, color: isDark ? Colors.white24 : Colors.black26),
          onTap: onTap,
        ),
      ),
    );
  }
}
