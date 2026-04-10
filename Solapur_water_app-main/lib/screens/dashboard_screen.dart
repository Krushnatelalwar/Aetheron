import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../theme/theme.dart';
import '../widgets/reusable_components.dart';
import '../l10n/app_localizations.dart';
import 'report_issue_screen.dart';
import 'map_screen.dart';
import 'chatbot_screen.dart';
import 'rainfall_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context);
    var localeProvider = Provider.of<LocaleProvider>(context);
    var l10n = AppLocalizations.of(context)!;

    // Enforce dark mode on start since original design is primarily dark
    if (themeProvider.themeMode == ThemeMode.light) {
        Future.microtask(() => themeProvider.toggleTheme());
    }

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: Text(l10n.get('title')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language, color: AppColors.primary),
            onSelected: (Locale locale) {
              localeProvider.setLocale(locale);
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<Locale>>[
              PopupMenuItem<Locale>(value: const Locale('en'), child: Text(l10n.get('english'))),
              PopupMenuItem<Locale>(value: const Locale('hi'), child: Text(l10n.get('hindi'))),
              PopupMenuItem<Locale>(value: const Locale('mr'), child: Text(l10n.get('marathi'))),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User Header
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                   Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                      image: const DecorationImage(
                        image: NetworkImage("https://lh3.googleusercontent.com/aida-public/AB6AXuDbrg7LcQVWNHCnjZyNm9Bx3XkbUJtN1fi7OUyLrRWAjsoA9ycWTvRmZb_WUBcFb3f8c29RZQF3t7pcejrmdnacmxr00bbBI8xMyOxkf6s8llTNiuHnjzDTVHcqHTiLeGuzELTRbzRfNzaP7-psH85XRlMoLTHDO0ux2-QepGqxdaMoGt4Ests9XpCNVsIB_XRz0SSmMO239EN6lcnwV2gIj2hPVKR9rM08f-TUwpb0AfCHLDI-Byk-9WlsaUHzQ4vpfxZkLlqgOXU"),
                        fit: BoxFit.cover,
                      )
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.get('user_name'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(l10n.get('user_ward'), style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                     decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                     ),
                     child: IconButton(icon: const Icon(Icons.notifications, color: AppColors.primary), onPressed: () {}),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Points Overview
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    borderColor: AppColors.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.water_drop, size: 16, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(l10n.get('jalpoints'), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white.withOpacity(0.7))),
                          ],
                        ),
                        const SizedBox(height: 8),
                         Row(
                           crossAxisAlignment: CrossAxisAlignment.baseline,
                           textBaseline: TextBaseline.alphabetic,
                           children: [
                             const Text("1,250", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                             const SizedBox(width: 8),
                             Text("+12%", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.greenAccent[400])),
                           ],
                         ),
                         const SizedBox(height: 8),
                         LinearProgressIndicator(value: 0.65, backgroundColor: AppColors.primary.withOpacity(0.2), valueColor: const AlwaysStoppedAnimation(AppColors.primary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    borderColor: Colors.greenAccent[400],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.eco, size: 16, color: Colors.greenAccent[400]),
                            const SizedBox(width: 4),
                            Text(l10n.get('ecopoints'), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white.withOpacity(0.7))),
                          ],
                        ),
                        const SizedBox(height: 8),
                         Row(
                           crossAxisAlignment: CrossAxisAlignment.baseline,
                           textBaseline: TextBaseline.alphabetic,
                           children: [
                             const Text("840", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                             const SizedBox(width: 8),
                             Text("+5%", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.greenAccent[400])),
                           ],
                         ),
                         const SizedBox(height: 8),
                         LinearProgressIndicator(value: 0.40, backgroundColor: Colors.greenAccent[400]!.withOpacity(0.2), valueColor: AlwaysStoppedAnimation(Colors.greenAccent[400])),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Equality Score
            GlassCard(
              child: Column(
                children: [
                  Text(l10n.get('equality_score'), style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7))),
                  const SizedBox(height: 16),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 150, height: 150,
                        child: CircularProgressIndicator(
                          value: 0.82,
                          strokeWidth: 12,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      ),
                      Column(
                        children: [
                           const Text("82", style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                           Text(l10n.get('excellent'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.get('better_than_avg'), textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.6))),
                ],
              ),
            ),
            const SizedBox(height: 16),

             // Latest Updates
             Row(
                children: [
                   const Icon(Icons.campaign, color: AppColors.primary),
                   const SizedBox(width: 8),
                   Text(l10n.get('municipality_updates'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
             ),
             const SizedBox(height: 8),
             GlassCard(
               padding: const EdgeInsets.all(12),
               child: Row(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Container(
                     padding: const EdgeInsets.all(8),
                     decoration: BoxDecoration(color: Colors.amber.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                     child: const Icon(Icons.engineering, color: Colors.amber),
                   ),
                   const SizedBox(width: 12),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text(l10n.get('maintenance_msg'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                         const SizedBox(height: 4),
                         Text(l10n.get('dept_time'), style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.5))),
                       ],
                     ),
                   )
                 ],
               ),
             ),
             const SizedBox(height: 16),
             
             // Quick Actions
             Row(
                children: [
                   const Icon(Icons.flash_on, color: AppColors.primary),
                   const SizedBox(width: 8),
                   Text(l10n.get('quick_actions'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
             ),
             const SizedBox(height: 8),
             GridView.count(
               shrinkWrap: true,
               physics: const NeverScrollableScrollPhysics(),
               crossAxisCount: 2,
               mainAxisSpacing: 12,
               crossAxisSpacing: 12,
               childAspectRatio: 2.5,
               children: [
                 _buildQuickActionButton(
                   context, 
                   icon: Icons.report_problem, 
                   label: l10n.get('report_issue'), 
                   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportIssueScreen()))
                 ),
                 _buildQuickActionButton(
                   context, 
                   icon: Icons.map, 
                   label: l10n.get('smart_map'), 
                   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen()))
                 ),
                 _buildQuickActionButton(
                   context, 
                   icon: Icons.smart_toy, 
                   label: l10n.get('ai_chat'), 
                   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatbotScreen()))
                 ),
                 _buildQuickActionButton(
                   context, 
                   icon: Icons.cloud, 
                   label: l10n.get('rainfall_pred'), 
                   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RainfallScreen()))
                 ),
               ],
             ),
             const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label, 
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
