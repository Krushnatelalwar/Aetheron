// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get smartMap => 'Smart Map';

  @override
  String get sensors => 'Sensors';

  @override
  String get aiAssistant => 'AI Assistant';

  @override
  String get profile => 'Profile';

  @override
  String get reportIssue => 'Report Issue';

  @override
  String get jalPoints => 'JalPoints';

  @override
  String get ecoPoints => 'EcoPoints';

  @override
  String get wardInequalityScore => 'Ward Inequality Score';

  @override
  String get pressureStatus => 'Pressure Status';

  @override
  String get municipalityUpdates => 'Municipality Updates';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get leak => 'Leak / Burst';

  @override
  String get illegalConnection => 'Illegal Connection';

  @override
  String get lowPressure => 'Low Pressure';

  @override
  String get waterTheft => 'Water Theft';

  @override
  String get issueWarning =>
      'Note: False reports will result in EcoPoint penalties. Verified reports earn rewards.';
}
