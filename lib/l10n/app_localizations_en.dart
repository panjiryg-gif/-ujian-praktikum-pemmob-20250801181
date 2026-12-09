// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Campus Events';

  @override
  String get register => 'Register';

  @override
  String get cancelRegistration => 'Cancel Registration';

  @override
  String get registrationSummary => 'Registration Summary';

  @override
  String get studentName => 'Student Name';

  @override
  String get eventName => 'Event Name';

  @override
  String get description => 'Description';

  @override
  String get joinedEvents => 'Joined Events';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterStudentName => 'Enter student name';
}
