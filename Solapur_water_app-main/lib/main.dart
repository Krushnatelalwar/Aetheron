import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/complaint_service.dart';
import 'services/sensor_stream_service.dart';
import 'services/device_service.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/citizen_dashboard.dart';
import 'screens/smart_water_map.dart';
import 'screens/sensor_monitoring.dart';
import 'screens/ai_chatbot_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/issue_reporting_screen.dart';
import 'screens/rainfall_monitoring_screen.dart';
import 'screens/ai_governance_dashboard.dart';
import 'screens/pressure_control_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/digital_twin_simulation.dart';
import 'screens/digital_twin_simulation.dart';
import 'screens/gamification_screen.dart';
import 'screens/register_screen.dart';
import 'screens/admin_ai_control_screen.dart';
import 'screens/iot_device_manager_screen.dart';

// Import generated localizations once flutter gen-l10n is run
// In this case, we'll continue using a manually bridge for the provided .arb content
// for the user to be able to run it immediately without gen-l10n if needed,
// but we'll set it up correctly.
import 'l10n/app_localizations.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => NotificationService()),
        ChangeNotifierProvider(create: (_) => ComplaintService()),
        Provider(create: (_) => SensorStreamService()),
        ChangeNotifierProvider(create: (_) => DeviceService()),
      ],
      child: const JalNirnayApp(),
    ),
  );
}

class JalNirnayApp extends StatelessWidget {
  const JalNirnayApp({super.key});

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context);
    var localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'JalNirnay AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      locale: localeProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/main': (context) => const MainNavigator(),
        '/report_issue': (context) => const IssueReportingScreen(),
        '/rainfall': (context) => const RainfallMonitoringScreen(),
        '/ai_governance': (context) => const AIGovernanceDashboard(),
        '/pressure_control': (context) => const PressureControlScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/simulation': (context) => const DigitalTwinSimulation(),
        '/gamification': (context) => const GamificationScreen(),
        '/admin_ai_control': (context) => const AdminAIControlScreen(),
        '/iot_devices': (context) => const IoTDeviceManagerScreen(),
      },
    );
  }
}

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  Locale get locale => _locale;

  void setLocale(Locale loc) {
    _locale = loc;
    notifyListeners();
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authService = Provider.of<AuthService>(context);
    final isAdmin = authService.isAdmin;

    // Build tabs based on role
    final List<Widget> citizenTabs = [
      const CitizenDashboard(),
      const SmartWaterMap(),
      const SensorMonitoringScreen(),
      const AIChatbotScreen(),
      const SettingsScreen(),
    ];

    final List<Widget> adminTabs = [
      const AIGovernanceDashboard(),         // Hub / Operational dashboard
      const SmartWaterMap(),                 // Live 3D Infrastructure map
      const SensorMonitoringScreen(),        // Live sensor charts
      const AdminAIControlScreen(),          // NEW: Intelligent Valve + AI Control
      const SettingsScreen(),
    ];

    final List<Widget> currentTabs = isAdmin ? adminTabs : citizenTabs;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: currentTabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: isAdmin ? 'Dashboard' : l10n.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.map_outlined),
              activeIcon: const Icon(Icons.map),
              label: l10n.smartMap,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.sensors),
              activeIcon: const Icon(Icons.settings_input_component),
              label: l10n.sensors,
            ),
            BottomNavigationBarItem(
              icon: isAdmin ? const Icon(Icons.manage_search_outlined) : const Icon(Icons.smart_toy_outlined),
              activeIcon: isAdmin ? const Icon(Icons.manage_search) : const Icon(Icons.smart_toy),
              label: isAdmin ? 'AI Control' : l10n.aiAssistant,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: l10n.profile,
            ),
          ],
        ),
      ),
    );
  }
}
